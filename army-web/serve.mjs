import {createServer} from 'node:http'
import {spawn} from 'node:child_process'
import {readFile} from 'node:fs/promises'
import {createInterface} from 'node:readline'
import {randomUUID} from 'node:crypto'
import {fileURLToPath} from 'node:url'

const cwd=fileURLToPath(new URL('.',import.meta.url))
const root='../FreeKill/FreeKill-release/packages/sgs4v4/test/'
const files=new Map([['/',['war.html','text/html']],['/war.js',['war.js','text/javascript']],['/war.css',['war.css','text/css']]])
let current,origin
function start(seed){
 const child=spawn('python',['-u','-B',root+'luarun.py','bridge/live.lua',String(seed)],{cwd,windowsHide:true,env:{...process.env,PYTHONIOENCODING:'utf-8',SGS4V4_TEST_ALL:'0'}})
 const g={id:randomUUID(),child,seed,history:[]}
 let tail=''
 const fail=()=>{
  if(g.frame?.kind==='end')return
  g.failed=true
  if(g===current)console.error('Engine stopped',tail.slice(-1200))
  g.reject?.(Error('对局中断，请重新开局'))
 }
 child.on('error',fail)
 child.stdin.on('error',fail)
 child.stderr.on('data',d=>tail=(tail+d).slice(-1500))
 const lines=createInterface({input:child.stdout})
 lines.on('line',line=>{
  if(!line.startsWith('@@')){tail=(tail+line+'\n').slice(-1500);return}
  try{
   const f=JSON.parse(line.slice(2))
   if(f.kind==='draft'){
     if(!Array.isArray(f.offers)||!f.offers.length||!f.actions?.length)throw Error('bad draft')
     f.players=[]
   }else if(!Array.isArray(f.players)||f.players.length!==8||!['play','response','discard','invoke','tactic','end'].includes(f.kind))throw Error('bad frame')
   for(const key of ['hand','actions','events'])if(!Array.isArray(f[key]))f[key]=[]
   for(const a of f.actions)if(!Array.isArray(a.targets))a.targets=[]
   if(f.kind==='tactic')for(const key of ['targets','cards'])if(!Array.isArray(f.skill[key]))f.skill[key]=[]
   for(const p of f.players)if(!Array.isArray(p.equip))p.equip=[]
   g.frame={...f,game:g.id,seed}
   g.history.push(...f.events)
   g.resolve?.(g.frame)
  }catch(e){tail+=e.message;fail();child.kill()}
 })
 child.on('close',fail)
 return g
}
function wait(g,action){
 g.pending=new Promise((resolve,reject)=>{
  const timer=setTimeout(()=>{g.failed=true;g.child.kill();reject(Error('等待引擎超时，请重新开局'))},90000)
  g.resolve=f=>{clearTimeout(timer);resolve(f)}
  g.reject=e=>{clearTimeout(timer);reject(e)}
  if(action!==undefined)g.child.stdin.write(action+'\n')
 }).finally(()=>{g.pending=null;g.resolve=g.reject=null})
 return g.pending
}
function request(data){
 const g=current
 if(data.type==='state'&&g&&!g.failed)return Promise.resolve(g.pending||g.frame).then(f=>({...f,events:g.history.slice()}))
 if(data.type==='start'||data.type==='state'){
   if(g?.pending)throw Error('对局正在结算')
   if(data.type==='start'&&g&&data.game!==g.id)throw Error('对局已更新，请刷新')
   const seed=data.seed??1
   if(!Number.isInteger(seed)||seed<1||seed>999999)throw Error('无效局号')
   g?.child.kill()
   current=start(seed)
   return wait(current)
 }
 if(!g||g.failed||g.pending||g.id!==data.game||g.frame.seq!==data.seq||g.frame.kind==='end')throw Error('操作已过期，请刷新')
 if(g.frame.kind==='discard'&&data.type==='choose'&&data.action!==-1){
   const ids=data.action
   if(!Array.isArray(ids)||ids.length!==g.frame.count||new Set(ids).size!==ids.length||!ids.every(id=>g.frame.actions.some(a=>a.id===id)))throw Error('弃牌无效')
   return wait(g,ids.join(','))
 }
 if(data.type!=='choose'||!Number.isInteger(data.action)||data.action===0&&g.frame.kind==='draft'||![0,-1].includes(data.action)&&!g.frame.actions.some(a=>a.id===data.action))throw Error('无效行动')
 if(g.frame.kind==='draft'&&data.terrain){
   const id=g.frame.maps.findIndex(t=>t.id===data.terrain)
   if(id<0)throw Error('未知地图')
   return wait(g,'T'+(id+1)+':'+data.action)
 }
 return wait(g,data.action)
}
const app=createServer(async(req,res)=>{
 res.setHeader('Cache-Control','no-store')
 res.setHeader('Content-Security-Policy',"default-src 'self'; style-src 'self' 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'")
 if('http://'+req.headers.host!==origin){res.writeHead(403).end();return}
 try{
  if(req.url==='/favicon.ico'){res.writeHead(204).end();return}
  const face=/^\/faces\/([a-z0-9_]+)\.jpg$/.exec(req.url)
  if(req.method==='GET'&&face){
    const dir=cwd+'../FreeKill/FreeKill-release/packages/standard/image/generals/'
    const image=await readFile(dir+face[1]+'.jpg').catch(()=>readFile(dir+'anjiang.jpg'))
    res.setHeader('Content-Type','image/jpeg')
    res.setHeader('Cache-Control','private, max-age=3600')
    return res.end(image)
  }
  if(req.method==='GET'&&files.has(req.url)){
    const [file,type]=files.get(req.url)
    res.setHeader('Content-Type',type+'; charset=utf-8')
    return res.end(await readFile(cwd+file))
  }
  if(req.method!=='POST'||req.url!=='/turn'||req.headers.origin!==origin||req.headers['content-type']!=='application/json'){res.writeHead(403).end();return}
  let body=''
  for await(const chunk of req){body+=chunk;if(body.length>1024)throw Error('请求过长')}
  res.setHeader('Content-Type','application/json')
  res.end(JSON.stringify(await request(JSON.parse(body))))
 }catch(e){res.writeHead(409);res.end(JSON.stringify({error:e.message}))}
})
app.listen(0,'127.0.0.1',()=>{
 origin='http://127.0.0.1:'+app.address().port
 console.log(origin)
 if(process.argv.includes('--open'))spawn('python',['-m','webbrowser','-t',origin],{windowsHide:true})
})
process.on('exit',()=>current?.child.kill())
process.on('SIGINT',()=>process.exit(0))
