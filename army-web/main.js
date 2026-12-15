import {timeline,states} from './replay.mjs'
import first from './match.json'
import second from './bridge/sample.json'
const alternate=location.search==='?second'
const sample=alternate?second:first
const replay=!location.search.includes('demo')
const frames=timeline(sample)
const $=s=>document.querySelector(s)
const cards={silver_lion:'白银狮子',role__wooden_ox:'木牛流马',zixing:'紫骍',yitian_sword:'倚天剑',collateral:'借刀杀人',tj__breastplate:'护心镜',hualiu:'骅骝',axe:'贯石斧',zhuahuangfeidian:'爪黄飞电',jueying:'绝影',thunder__slash:'雷杀',jishen_bow:'姬神弓',tj__halberd:'方天画戟',fire__slash:'火杀',blade:'青龙偃月刀',crossbow:'诸葛连弩',dark_armor:'黑光铠',dayuan:'大宛',dilu:'的卢',double_swords:'雌雄双股剑',eight_diagram:'八卦阵',five_elements_fan:'五行鹤翎扇',guding_blade:'古锭刀',moon_spear:'银月枪',nioh_shield:'仁王盾',qinggang_sword:'青釭剑',spear:'丈八蛇矛',triblade:'三尖两刃刀',vine:'藤甲',archery_attack:'万箭齐发',savage_assault:'南蛮入侵',slash:'杀',jink:'闪',peach:'桃',analeptic:'酒',fire_slash:'火杀',thunder_slash:'雷杀',duel:'决斗',dismantlement:'过河拆桥',snatch:'顺手牵羊',nullification:'无懈可击',iron_chain:'铁索连环',fire_attack:'火攻',ex_nihilo:'无中生有',amazing_grace:'五谷丰登',god_salvation:'桃园结义',indulgence:'乐不思蜀',supply_shortage:'兵粮寸断',lightning:'闪电'}
function describe(e){
 if(!e)return '八军列阵　·　旗色仅区分席位'
 const name=cards[e.card]??e.card
 switch(e.type){
 case 'card':return e.source+' 席　'+name+(e.targets.length?'　→　'+e.targets.join('、')+' 席':'')
 case 'response':return e.seat+' 席响应　'+name
 case 'health':return e.seat+' 席体力　'+e.hp+' / '+e.maxHp
 case 'status':return e.seat+' 席　'+states[e.state]
 case 'replacement':return e.seat+' 席　援军接替'
 case 'end':return '战局结束　·　已回放全部公开记录'
 }
}
import * as T from 'three'
import {scene,cam,r,rand,box,cone,rock,disk,part,group,shadow,soldier} from './world.js'
part(box,0x929254,0,-.51,0,160,1,160)
for(let j=0;j<2300;j++){
 let x=rand()*64-32,z=rand()*44-22
 part(disk,[0x83894d,0x9d995e,0xada166][j%3],x,.002+rand()*.01,z,.4+rand()*2,.2+rand(),1,-Math.PI/2)
}
for(let j=0;j<650;j++){
 let x=rand()*76-38,z=rand()*54-33
 if(Math.abs(x)<18&&Math.abs(z)<12||Math.abs(z)<1.5)continue
 if(z<-16||Math.abs(x)>23){
 let a=3+rand()*10
 part(rock,j%2?0x606e53:0x596655,x,-1,z,a,a*1.4,a,0,x);continue}
 let a=1+rand()*2
 shadow(x,z,a);part(box,0x513e2a,x,.5,z,.2,1,.2)
 part(cone,j%2?0x354f35:0x48643c,x,a*.54,z,a*.63,a,a*.63)
}
part(box,0xb6a076,0,0,0,3,.04,40)
part(box,0xc7bd91,0,0,0,90,.06,3.1)
part(box,0x407e83,0,0,0,90,.07,2.45)
for(let j=0;j<120;j++)part(box,0x89b4ae,rand()*55-27,.04,rand()*2.3-1.15,rand(),.01,.034)
for(let j=-5;j<=5;j++)part(box,0x926841,0,.1,j*.33,3.5,.16,.3)
for(let x of [-1.6,1.6])part(box,0x563722,x,.44,0,.1,.14,3.8)
group()
const units=[]
for(let j=0;j<8;j++){
 const blue=j>=4,k=j%4,c=replay?[0x944329,0x225c78,0x695187,0x32704e,0x886128,0x973954,0x355497,0x166565][j]:blue?0x165198:0xb32d1c,dir=blue?-1:1,x=(k-1.5)*8,z=-dir*(k===1||k===2?5:6.5)
 const label=document.createElement('span')
 label.style.setProperty('--c',replay?'#edd39b':blue?'#76cfff':'#ff8561')
 document.querySelector('main').append(label)
 const rows=[]
 for(let a=0;a<4;a++){
 for(let b=-3;b<=3;b++)soldier(b*.78,(a-1.5)*.88,c,dir)
 rows.push(group())}
 part(box,0x472d1b,0,1.8,0,.09,3.6,.09)
 part(box,c,.8,2.84,0,1.6,1.13,.06)
 part(box,0xf5cf74,.78,2.84,0,.49,.49,.09,0,0,.785)
 part(cone,0xe9be66,0,3.71,0,.26,.4,.26)
 const flag=group(),army=new T.Group()
 army.add(...rows,flag);army.position.set(x,0,z);scene.add(army)
 units.push({army,rows,label,x,z,hp:4,name:(blue?'青':'赤')+['·左翼','·中军','·前锋','·右翼'][k]})
}
const status=document.querySelector('#status'),buttons=[...document.querySelectorAll('button')]
let angle=0,drag=null,active=null
function view(){
 const aspect=innerWidth/innerHeight,w=Math.max(39,23*aspect)
 Object.assign(cam,{left:-w/2,right:w/2,top:w/aspect/2,bottom:-w/aspect/2,near:.1,far:180})
 cam.position.set(44*Math.sin(angle),35,44*Math.cos(angle));cam.lookAt(0,0,1);cam.updateProjectionMatrix()
 r.setSize(innerWidth,innerHeight)
}
onresize=view;view()
r.domElement.style.touchAction='none'
r.domElement.onpointerdown=e=>drag=e.clientX
onpointermove=e=>{if(drag!==null){angle=T.MathUtils.clamp(angle+(drag-e.clientX)*.002,-.28,.28);drag=e.clientX;view()}}
onpointerup=onpointercancel=()=>drag=null
function refresh(){
 units.forEach(u=>{
 u.rows.forEach((row,i)=>row.visible=i<u.hp)
 u.label.innerHTML=u.name+'　'+u.hp+'/4<i style="clip-path:inset(0 '+(100-u.hp*25)+'% 0 0)"></i>'
 })
}
function clear(){
 if(active)for(const {fx} of active.targets){scene.remove(fx);fx.children.forEach(m=>{m.dispose();m.material.dispose()})}
 active=null;buttons[0].disabled=buttons[1].disabled=false
 units.forEach(u=>u.army.position.set(u.x,0,u.z))
}
function play(rain,event){
 if(!event){
 if(active)return
 if(units.some(u=>u.hp===1))units.forEach(u=>u.hp=4)
 refresh()
 buttons[0].disabled=buttons[1].disabled=true
 status.textContent=rain?'万箭齐发　·　箭雨越过河谷':'南蛮入侵　·　突击队冲阵'
 }
 const targets=[]
 units.forEach((u,j)=>{
 if(event?!event.targets.includes(j+1):j===5)return
 for(let n=0;n<32;n++){
 const x=rand()*6-3,z=rand()*3-1.5
 if(rain)part(box,0x402718,x,rand()*1.6,z,.065,1.7,.065,-.25)
 else if(n<14)soldier((n%7-3)*.75,Math.floor(n/7),0x955120,-1)
 if(!rain)part(rock,0xc5a576,x,rand()*.7,z+2,.84,.64,.9)
 }
 targets.push({u,fx:group(),delay:(event?event.targets.indexOf(j+1):targets.length)*.16,hit:false,avoid:(j+(rain?0:1))%3===0})
 })
 active={source:units[(event?.source??6)-1],rain,targets,start:performance.now()}
}
buttons[0].onclick=()=>play(true)
buttons[1].onclick=()=>play(false)
buttons[2].onclick=()=>{clear();angle=0;view();units.forEach(u=>u.hp=4);refresh();status.textContent='已重置　·　选择战法'}
let cursor=0,playing=false,elapsed=0,last=0
const bar=$('#position'),toggle=$('#toggle'),speed=$('#speed')
function pause(){
 playing=false;toggle.textContent=cursor===frames.length-1?'重播':'播放'
}
function show(n,animate=false){
 clear()
 cursor=n;elapsed=0
 const e=sample.events[n-1]
 status.textContent=describe(e)
 bar.value=n
 $('#count').textContent=n+' / '+bar.max
 units.forEach((u,i)=>{
   const s=frames[n][i],ratio=Math.max(0,Math.min(1,s.hp/s.maxHp))
   u.army.visible=s.state==='active'
   u.rows.forEach((row,j)=>row.visible=j<Math.ceil(ratio*4))
   u.label.className=(e?.seat===i+1||e?.source===i+1)?'focus':e?.targets?.includes(i+1)?'target':''
   u.label.innerHTML=(i+1)+'席　'+(s.state==='active'?'':states[s.state]+' ')+s.hp+'/'+s.maxHp+'<i style="width:'+ratio*100+'%"></i>'
 })
 if(animate&&e?.type==='card'&&['archery_attack','savage_assault'].includes(e.card)&&e.targets.length){
   play(e.card==='archery_attack',e)
 }
 if(!playing||n===frames.length-1)pause()
}
if(replay){
 if(alternate){$('#other').href='index.html';$('#other').textContent='第一局'}
 document.addEventListener('visibilitychange',()=>{if(document.hidden)pause()})
 $('#demo').hidden=true
 bar.max=frames.length-1
 show(0)
 toggle.onclick=()=>{
   if(playing){pause();return}
   if(cursor===frames.length-1)show(0)
   playing=true;last=performance.now();toggle.textContent='暂停'
 }
 bar.oninput=()=>{pause();show(+bar.value)}
 for(const button of document.querySelectorAll('[data-step]')){
   button.onclick=()=>{pause();show(Math.min(+bar.max,Math.max(0,cursor+Number(button.dataset.step))))}
 }
}else{
 $('#controls').hidden=true
 $('#mode').href='index.html';$('#mode').textContent='返回回放'
 status.textContent='选择战法，观看蓝方中军发动攻势'
 refresh()
}
r.setAnimationLoop(now=>{
 if(replay&&playing){
   elapsed+=Math.min(105,Math.max(0,now-last))*Number(speed.value)
   last=now
   while(playing&&elapsed>=(active?2800:850)){
     const rest=elapsed-(active?2800:850)
     show(cursor+1,true)
     if(playing&&!active)elapsed=rest
   }
 }

 if(active){
 const {rain,targets,start,source}=active,t=(replay?elapsed:now-start)/1000
 for(const a of targets){
 const {u,fx,delay,avoid}=a,p=(t-delay)/1.35
 fx.visible=p>=0&&p<1.14
 const f=Math.max(0,Math.min(p,1))
 fx.position.set(rain?source.x+(u.x-source.x)*f:u.x,rain?1+28*f*(1-f):0,rain?source.z+(u.z-source.z)*f:u.z+7*(1-f))
 fx.scale.setScalar(Math.max(0,Math.min(1,(1.14-p)*7,p*6)))
 if(replay)continue
 if(p>=1&&!a.hit){a.hit=true;if(!avoid)u.hp--;refresh();status.textContent=u.name+(avoid?'　·　成功响应':'　·　体力 −1')}
 if(p>=1&&p<1.25)u.army.position.x=u.x+Math.sin((p-1)*Math.PI*4)*(avoid?1.4:.32)
 else u.army.position.x=u.x
 }
 if(!replay&&t>2.8){clear();status.textContent='演示结束　·　'+targets.filter(a=>!a.avoid).length+' 支部队受损，响应结果为预设'}
 }
 cam.updateMatrixWorld()
 for(const u of units){
 const v=u.army.position.clone();v.y=3.95;v.project(cam)
 u.label.style.left=(v.x+1)*50+'%';u.label.style.top=(1-v.y)*50+'%'
 }
 r.render(scene,cam)
})



