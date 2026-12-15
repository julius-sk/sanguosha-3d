import {spawn} from 'node:child_process'
import {once} from 'node:events'
import assert from 'node:assert/strict'
const server=spawn(process.execPath,['serve.mjs'],{stdio:['ignore','pipe','inherit']})
try{
 const origin=String((await once(server.stdout,'data'))[0]).trim()
 async function post(data,expected=200){
  const res=await fetch(origin+'/turn',{method:'POST',headers:{origin,'content-type':'application/json'},body:JSON.stringify(data)})
  const f=await res.json()
  assert.equal(res.status,expected,JSON.stringify(f).slice(0,130))
  return f
 }
 let f=await post({type:'state'})
 const choose=action=>({type:'choose',game:f.game,seq:f.seq,action})
 const terrain=process.argv.includes('--terrain')
 for(const seed of terrain?[1,2]:[1,2,3,4]){
   if(seed>1)f=await post({type:'start',game:f.game,seed})
   assert.equal(f.kind,'draft')
   assert.equal(f.leaders.length,2)
   await post(choose(0),409)
   const pair=f.actions[0]
   const first=f.offers[pair.first-1],backup=f.offers[pair.backup-1]
   const map=seed===1?'ford':'lake'
   if(terrain)await post({...choose(pair.id),terrain:'invalid'},409)
   f=await post({...choose(pair.id),terrain:terrain?map:''})
   if(terrain)assert.equal(f.terrain.id,map)
   else assert(!f.terrain)
   assert.equal(f.current.name,first.name)
   assert.equal(f.backup.name,backup.name)
   assert(f.players.every(p=>!Object.hasOwn(p,'backup')))
   console.log('seed',seed,first.name,backup.name)
   const old=choose(0)
   await post(choose(999999),409)
   let total=0,responses=0,env=0
   while(f.kind!=='end'&&f.seq<140){
     if(f.kind==='response')responses++
     const id=f.kind==='discard'?f.actions.slice(0,f.count).map(a=>a.id):f.kind==='play'?(f.actions.find(a=>a.card!=null)?.id??0):f.actions[0]?.id??0
     if(f.kind==='response')assert.ok(f.prompt)
     console.log(f.seq,f.kind, f.hand.find(c=>c.id===f.actions[0]?.card)?.name,f.actions[0]?.targets)
     f=await post(choose(id))
     if(f.seq===3)await post(old,409)
     if(terrain){
       assert.equal(f.terrain.id,map)
       env+=f.events.filter(e=>e.type==='terrain').length
     }
     total+=f.events.length
   }
   console.log('FINISHED',seed,f.kind,f.winner,total,responses,env)
   assert.ok(f.winner)
 }
}finally{server.kill()}

