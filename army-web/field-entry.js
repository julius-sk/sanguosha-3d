import * as T from 'three'
import {scene,cam,r,rand,box,cone,rock,disk,part,group,shadow,soldier} from './world.js'
import {timeline,states} from './replay.mjs'
import game from './bridge/sample.json'
const frames=timeline(game),start=18,end=29,attack=game.events[start]
if(attack.card!=='savage_assault'||attack.source!==4)throw Error('Unexpected replay fixture')
const $=s=>document.querySelector(s)
const message=$('#message'),act=$('#act'),pick=$('#pick'),watch=$('#watch')
const tau=Math.PI*2
scene.fog=new T.FogExp2(0xc7c7aa,.006)
part(box,0x898955,0,-.5,0,160,1,160)
for(let i=0;i<2500;i++){
 const x=rand()*70-35,z=rand()*46-23
 part(disk,[0x828552,0x99945c,0x989055,0x888752][i%4],x,.001+.013*rand(),z,rand()*3+.2,rand()*1.45+.05,1,-Math.PI/2)
}
for(let i=0;i<1300;i++){
 const x=rand()*90-45,z=rand()*62-35,d=Math.hypot(x/23,z/16)
 if(d<1.02||Math.abs(z)<2||Math.abs(x)<3||Math.hypot(x/22,z/28)<1&&Math.abs(z)>14&&Math.abs(x)<16)continue
 if(d>1.34){
   const a=5+rand()*9
   part(rock,i%2?0x465d55:0x5b6c56,x,-2,z,a,a*(.7+rand()),a,0,x)
 }else{
   const a=1+rand()*2.3
   shadow(x,z,a);part(box,0x61422a,x,.4,z,.14,1,.14)
   for(let y=0;y<2;y++)part(cone,y?0x3a5c3c:0x284638,x,a*(.42+y*.28),z,a*(.62-y*.2),a*.68,a*(.62-y*.2))
 }
}
part(box,0xb9a16c,0,.01,0,3.5,.04,60)
part(box,0xc4b481,0,.025,0,100,.04,3.5)
part(box,0x417a79,0,.03,0,100,.05,2.6)
for(let i=0;i<180;i++)part(box,0x83aaa0,rand()*56-28,.06,rand()*2.4-1.2,rand(),.01,.04)
for(const x of [-18,0,18]){
 const w=x===0?4:7
 for(let i=-7;i<=7;i++)part(box,0x966e47,x,.09,i*.3,w,.12,.28)
 for(const k of [-1,1])part(box,0x4b3527,x+k*w*.48,.28,0,.1,.26,4.6)
}
group()
const colors=[0x18637a,0x92442b,0x6c4885,0xa57622,0x367345,0x7d3444,0x36528a,0x38706a]
const armies=colors.map((color,i)=>{
 const seat=i+1,t=i*tau/8
 const army=new T.Group(),ranks=[]
 for(let j=0;j<8;j++){
   for(let k=0;k<12;k++)soldier((k-5.5)*.79,(j-3.5)*.88,color,-1)
   const rank=group()
   rank.scale.setScalar(.54)
   ranks.push(rank);army.add(rank)
 }
 army.rotation.y=-t
 part(box,0x402817,0,1.7,0,.085,3.4,.085)
 part(box,color,.86,2.57,0,1.72,1.32,.065)
 part(box,0xf2d189,.85,2.57,0,.62,.62,.095,0,0,.785)
 part(cone,0xf3d492,0,3.58,0,.24,.44,.24)
 const flag=group()
 const ring=new T.Mesh(new T.RingGeometry(3.24,3.37,64),new T.MeshBasicMaterial({transparent:true,opacity:.88}))
 ring.rotation.x=-Math.PI/2
 const anchor=new T.Group()
 anchor.add(army,flag,ring);scene.add(anchor)
 const label=document.createElement('button')
 label.id='seat'+seat;label.onclick=()=>choose(seat)
 $('#flags').append(label)
 return {anchor,army,ranks,flag,ring,label,seat,t}
})
let mode='inspect',selected=1,n=start,running=false,clock=0,last=0
const legal=[2,8]
function layout(){
 const aspect=innerWidth/innerHeight,h=Math.max(innerHeight<540?42:35,47/aspect)
 Object.assign(cam,{left:-h*aspect/2,right:h*aspect/2,top:h/2,bottom:-h/2,near:.1,far:180})
 cam.position.set(0,47,43);cam.lookAt(0,0,1);cam.updateProjectionMatrix();cam.updateMatrixWorld()
 r.setSize(innerWidth,innerHeight)
 for(const {anchor,t,label} of armies){
   anchor.position.set(-18*Math.sin(t),.17,Math.min(24,Math.max(12,h*.31))*Math.cos(t))
   const v=anchor.position.clone();v.y=4;v.project(cam)
   label.style.left=(1+v.x)*50+'%';label.style.top=(1-v.y)*50+'%'
 }
}
window.onresize=layout;layout()
function update(){
 const film=mode==='film',practice=mode==='pick',e=game.events[n-1]
 for(const a of armies){
   const {seat,label,ring}=a,s=frames[n][seat-1],alive=s.state==='active'
   const marked=film?(n>start&&(e.seat??e.source)===seat):seat===selected
   const eligible=practice&&legal.includes(seat)
   const threatened=film&&n===start+1&&attack.targets.includes(seat)
   const ratio=Math.max(0,Math.min(1,s.hp/s.maxHp))
   a.army.visible=a.flag.visible=alive
   a.ranks.forEach((row,i)=>row.visible=i<Math.round(8*ratio))
   ring.visible=marked||eligible||threatened
   ring.material.color.set(marked?0xffdc74:eligible?0x91fff0:0xff784a)
   label.className=marked?'marked':eligible?'eligible':''
   label.innerHTML=seat+'席'+(seat===1?' · 我':'')+'　'+(alive?s.hp+'/'+s.maxHp:states[s.state])+'<i style="width:'+100*ratio+'%"></i>'
   label.disabled=film
 }
 pick.setAttribute('aria-pressed',String(practice));watch.setAttribute('aria-pressed',String(film))
 act.hidden=mode==='inspect'
 act.disabled=practice&&!selected
 act.textContent=film?(running?'暂停':n===end?'重播':'继续'):'确认目标'
 if(film){
   const info=n===start?'四席准备发动南蛮入侵':e.type==='card'?'四席发动南蛮入侵 · 七席受威胁':
     e.seat+' 席　'+(e.type==='status'?states[e.state]:e.type==='replacement'?'援军接替 · 4/4':'体力 '+e.hp+'/'+e.maxHp)
   message.textContent='第二局 · '+n+'　'+info+(n===end?'　片段结束':'')
 }else if(practice)message.textContent=selected?'一席 → '+selected+'席　再次点击可取消':'模拟出杀 · 请选择相邻的二席或八席'
 else{
   const s=frames[n][selected-1]
   message.textContent=selected+' 席 · 体力 '+s.hp+'/'+s.maxHp+'　点军旗查看，旗色仅区分席位'
 }
}
function choose(seat){
 if(mode==='film')return
 if(mode==='pick'&&!legal.includes(seat)){message.textContent='练习限定二席或八席，当前选择未变';return}
 selected=mode==='pick'&&selected===seat?0:seat;update()
}
function reset(next){
 running=false;mode=next;n=start;clock=0;selected=next==='pick'?0:1;update()
}
$('#reset').onclick=()=>reset('inspect')
pick.onclick=()=>reset('pick')
watch.onclick=()=>{reset('film');running=true;last=performance.now();update()}
act.onclick=()=>{
 if(mode==='pick'){
   if(!legal.includes(selected))return
   mode='inspect';update();message.textContent='已选 '+selected+' 席 · 练习完成，未提交出牌'
 }else{
   if(n===end){n=start;clock=0}
   running=!running;last=performance.now();update()
 }
}
document.addEventListener('visibilitychange',()=>{if(document.hidden&&running){running=false;update()}})
const ray=new T.Raycaster(),ground=new T.Plane(new T.Vector3(0,1,0),-.17)
r.domElement.onclick=ev=>{
 ray.setFromCamera({x:2*ev.clientX/innerWidth-1,y:1-2*ev.clientY/innerHeight},cam)
 const point=ray.ray.intersectPlane(ground,new T.Vector3())
 if(point)for(const a of armies)if(a.anchor.position.distanceTo(point)<3.5){choose(a.seat);break}
}
update()
r.setAnimationLoop(now=>{
 if(running){
   clock+=Math.min(150,Math.max(0,now-last));last=now
   if(clock>=1100){clock-=1100;n++;if(n===end)running=false;update()}
 }
 for(const a of armies){
   const e=game.events[n-1]
   const active=mode==='film'&&n>start&&e.seat===a.seat
   const p=Math.min(1,clock/800)
   a.army.position.z=active?(e.type==='replacement'?2*(1-p):e.type==='health'?.48*Math.sin(p*Math.PI):0):0
   a.flag.rotation.y=.13*Math.sin(now*.002+a.seat)
 }
 r.render(scene,cam)
})
