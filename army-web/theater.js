import {dress,moveRanks} from './infantry-motion.js'
import {waterways} from './waterways.js'
import {cavalry} from './cavalry.js'
import {regiment} from './regiment.js'
﻿import {massEffect} from './mass-effect.js'
import * as T from 'three'
const TAU=Math.PI*2,clamp=x=>Math.max(0,Math.min(1,x))
const places=[[0,11],[-11.6,8.2],[-16.7,0],[-12,-8.6],[0,-11.4],[12,-8.6],[16.7,0],[11.6,8.2]]
const palette=[0x0e6d79,0x934330,0x554485,0x285541,0xa43023,0x24517b,0xac6425,0x743451]
export function landscape(parent,select){
 const scene=new T.Scene(),cam=new T.OrthographicCamera(),r=new T.WebGLRenderer({antialias:true,alpha:false})
 parent.prepend(r.domElement)
 r.setPixelRatio(Math.min(1.6,devicePixelRatio))
 scene.background=new T.Color(0xe3d1aa)
 scene.fog=new T.Fog(0xe8dab7,71,99)
 scene.add(new T.HemisphereLight(0xfff4dd,0xb3ac98,1.68))
 const sun=new T.DirectionalLight(0xffe1a5,2.05)
 sun.position.set(-15,21,-5);scene.add(sun)
 let seed=20478
 const rand=()=> (seed=seed*16807%2147483647)/2147483647
 const box=new T.BoxGeometry(),cone=new T.ConeGeometry(.5,1,7),roof=new T.CylinderGeometry(.28,.72,1,4),rock=new T.DodecahedronGeometry(.5),disc=new T.CircleGeometry(.5,13)
 const batches=new Map(),dummy=new T.Object3D()
 let cuts=null
 function add(g,c,x,y,z,w,h,d,rx=0,ry=0,rz=0){
   if(!batches.has(g))batches.set(g,[])
   dummy.position.set(x,y,z);dummy.scale.set(w,h,d);dummy.rotation.set(rx,ry,rz);dummy.updateMatrix()
   batches.get(g).push([dummy.matrix.clone(),new T.Color(c)])
 }
 const mat=new T.MeshStandardMaterial({flatShading:true})
 function batch(){
   const root=new T.Group()
   for(const [geo,items] of batches){
     const mesh=new T.InstancedMesh(geo,mat,items.length)
     items.forEach(([m,c],i)=>{mesh.setMatrixAt(i,m);mesh.setColorAt(i,c)})
     if(cuts){
       mesh.userData.counts=cuts.get(geo)
       mesh.computeBoundingSphere()
     }
     root.add(mesh)
   }
   batches.clear()
   return root
 }
 const shade=(x,z,w,d,y=.018)=>add(disc,0x484d35,x,y,z,w,d,1,-Math.PI/2)
 // Continuous earth texture with wind-worn tracks.
 const c=document.createElement('canvas');c.width=c.height=2048
 const ctx=c.getContext('2d')
 ctx.fillStyle='#97975e';ctx.fillRect(0,0,2048,2048)
 ctx.translate(1024,1024);ctx.scale(32,32)
 for(let i=0;i<36000;i++){
   const a=i<1100?2.6:i<5200?.68:.13
   ctx.fillStyle=['#53693b28','#cfb67441','#ebc99032','#74805049'][i%4]
   ctx.beginPath();ctx.ellipse(rand()*64-32,rand()*64-32,a*rand(),a*.54*rand(),rand(),0,TAU);ctx.fill()
 }
 for(const [x,z] of places){
   for(let i=0;i<16;i++){
     ctx.lineWidth=rand()*.72;ctx.strokeStyle='#e2b47f20';ctx.beginPath()
     ctx.moveTo(x+rand()*2-1,z);ctx.quadraticCurveTo(x*.62+rand()*2-1,z*.4,rand()*1.8-.9,0);ctx.stroke()
   }
 }
 for(const [x,z] of places){
   const fade=ctx.createRadialGradient(x,z,.2,x,z,4)
   fade.addColorStop(0,'#6e4c3077');fade.addColorStop(.78,'#b9885350');fade.addColorStop(1,'#e4bb8000')
   ctx.fillStyle=fade;ctx.fillRect(x-4,z-4,8,8)
 }
 for(let i=0;i<42000;i++){
   ctx.fillStyle=i%2?'#efe2ad38':'#2e462a2b'
   ctx.fillRect(rand()*64-32,rand()*64-32,.02+rand()*.09,.024)
 }
 const texture=new T.CanvasTexture(c);texture.colorSpace=T.SRGBColorSpace;texture.anisotropy=4
 const land=new T.Mesh(new T.PlaneGeometry(64,64),new T.MeshStandardMaterial({map:texture}))
 land.rotation.x=-Math.PI/2;scene.add(land)
 // Water, river stones, foam and wooden crossings.
 for(let i=0;i<220;i++){
   const x=i*.3-33,z=.45*Math.sin(x*.34),w=3.22+.44*Math.cos(x*.5)
   add(box,0xcebb90,x,.012,z,.34,.015,w+1+rand()*.26)
   add(box,0x659892,x,.026,z,.32,.025,w+.22)
   add(box,0x377578,x,.034,z,.32,.02,w-.28)
   add(box,0x295d68,x,.04,z,.32,.02,w*.48)
   if(rand()<.4)add(rock,0x868675,x,.065,z+(rand()>.5?-1:1)*(w/2+.2),.18+rand()*.45,.12+rand()*.36,.33)
 }
 for(let i=0;i<420;i++)add(box,i%3?0x659c99:0xccceac,rand()*60-30,.058,rand()*2.4-1.2,.07+rand()*.53,.008,.026)
 scene.add(batch())
 const bridges=[]
 for(const x of [-16.7,16.7,0]){

   const w=x===0?3.2:6.8
   for(let j=-11;j<=11;j++)add(box,j%2?0x93613d:0x9c6e44,x,.11,j*.26,w,.16,.244)
   for(const s of [-1,1]){
     const a=x+s*w*.49
     add(box,0x64341f,a,.52,0,.09,.1,6)
     for(const j of [-1,1]){
       add(box,0x7f3121,a,.77,j*2.96,.145,1.46,.145)
       add(roof,0x293634,a,1.56,j*2.96,.52,.29,.52,0,Math.PI/4)
       add(box,0xf1b059,a,1.29,j*2.96,.26,.33,.26)
       add(cone,0xd9ab54,a,1.74,j*2.96,.12,.23,.12)
     }
     for(let k=-3;k<=3;k++){
       add(box,0x543322,a,.35,k,.14,.8,.14)
       add(box,0xcd9f58,a,.76,k,.17,.06,.17)
     }
   }
   const span=batch();scene.add(span);bridges.push(span)
 }
 function tower(x,z,h){
   shade(x+.45,z,2.7,1.9)
   add(box,0x776956,x,h*.29,z,1.4,h*.58,1.4)
   for(const level of [h*.55,h*.96]){
     add(box,0x693720,x,level,z,1.88,.17,1.88)
     for(const a of [-.67,.67])for(const b of [-.67,.67])add(box,0x753519,x+a,level+.47,z+b,.13,1,.13)
     add(roof,0x273535,x,level+1,z,2.65,.75,2.65,0,Math.PI/4)
     add(box,0xd19743,x,level+.49,z,.6,.45,.6)
   }
   add(cone,0xb79a5a,x,h+1.63,z,.25,.9,.25)
 }
 for(const side of [-1,1]){
   for(const i of [-1,1])tower(i*5.75,side<0?-13.6:16.7,2.15)
   for(let i=-25;i<=25;i++){
     if(Math.abs(i)<4)continue
     add(box,0x63482f,i*.39,.68,side<0?-14.2:17.8,.34,1.33+rand()*.29,.32)
     add(cone,0xae8d5b,i*.39,1.56,side<0?-14.2:17.8,.36,.42,.35)
   }
   for(let i=0;i<6;i++){
     const x=side*(20.6+rand()*2.2),z=(i<3?-1:1)*(4.8+i%3*2.1)
     shade(x+.5,z,2.85,1.68)
     add(cone,0xe1c491,x,.83,z,2.45,1.66,2.45)
     add(cone,0x713927,x,1.48,z,.72,.53,.72)
   }
 }
 for(let i=0;i<2100;i++){
   const x=rand()*86-43,z=rand()*59-36,d=Math.hypot(x/21,z/15)
   if(d<1.05||Math.abs(z)<2.4||Math.abs(x)<10&&Math.abs(z)<20||Math.abs(x)>18&&Math.abs(x)<24&&Math.abs(z)<10)continue
   if(d>1.46){
     const a=4+rand()*10
     add(rock,[0x3d554a,0x58685a,0x63705a][i%3],x,-2,z,a,a*(.7+rand()),a,0,x)
   }else{
     const a=.92+rand()*2.45
     shade(x+.22,z,a*.81,a*.49)
     add(box,0x4f3427,x,.42,z,.13,1,.13)
     if(i%5===0){
       add(rock,i%2?0xbc6d2e:0xbc973c,x,a*.58,z,a*.84,a*.85,a*.78)
     }else for(let k=0;k<3;k++)add(cone,[0x1f4035,0x32543b,0x446342][k],x,a*(.37+.2*k),z,a*(.67-.128*k),a*.6,a*(.67-.128*k))
   }
 }
 scene.add(batch())
 const glints=new T.InstancedMesh(box,new T.MeshBasicMaterial({color:0xffe9b9,transparent:true,opacity:.73}),84)
 const waves=Array.from({length:glints.count},()=>[rand()*50-25,rand()*1.7-.85,rand()*TAU])
 glints.frustumCulled=false;scene.add(glints)
 const flecks=new T.BufferGeometry()
 const dust=new Float32Array(175*3)
 for(let i=0;i<dust.length;i+=3){
   dust[i]=rand()*52-26;dust[i+1]=rand()*5;dust[i+2]=rand()*30-15
 }
 flecks.setAttribute('position',new T.BufferAttribute(dust,3))
 const motes=new T.Points(flecks,new T.PointsMaterial({color:0xffdfa0,size:1.7,opacity:.57,transparent:true}))
 scene.add(motes)
 // A regiment uses one instanced draw per geometry, in front-to-back order.
 const armor=new T.MeshStandardMaterial({roughness:.6,metalness:.18})
 function standard(u,color,name){
   const c=document.createElement('canvas');c.width=384;c.height=320
   const ctx=c.getContext('2d')
   ctx.fillStyle='#'+color.toString(16).padStart(6,'0');ctx.fillRect(0,0,384,320)
   ctx.lineWidth=7;ctx.strokeStyle='#c59a56';ctx.strokeRect(6,6,372,308)
   ctx.lineWidth=2;ctx.strokeRect(17,17,350,286)
   ctx.font='bold 238px KaiTi, SimSun, serif';ctx.textAlign='center';ctx.textBaseline='middle'
   ctx.fillStyle='#fff1bd';ctx.fillText(name.slice(0,1),192,172)
   for(let i=0;i<384;i++){
     ctx.fillStyle='rgba(11,6,3,'+(.15+.12*Math.sin(i*.045))+')';ctx.fillRect(i,0,1,320)
   }
   const tex=new T.CanvasTexture(c);tex.colorSpace=T.SRGBColorSpace
   u.banner.material.map?.dispose()
   u.banner.material.map=tex;u.banner.material.needsUpdate=true
 }
 function troops(color,i,detail){
   let state=120+i
   cuts=new Map()
   function mark(){
     for(const [geo,items] of batches){
       if(!cuts.has(geo))cuts.set(geo,[0])
       cuts.get(geo).push(items.length)
     }
   }
   regiment({add,box,cone,disc,shade,mark,rand:()=> (state=state*16807%2147483647)/2147483647},color,detail)
   const group=batch()
   cuts=null
   dress(group,color,armor)
   return group
 }
 const units=places.map(([x,z],i)=>{
   const color=palette[i],root=new T.Group(),base=i===2||i===6?.205:.027
   root.position.set(x,base,z);scene.add(root)
   const ranks=troops(color,i,false)
   ranks.rotation.y=Math.atan2(x,z)
   root.add(ranks)
   for(const a of [-1,0,1]){
     const h=a===0?3:1.6
     add(box,0x3f291c,a*1.77,h/2,.05,.06,h,.06)
     add(cone,0xe5b956,a*1.77,h+.09,.05,.17,.34,.17)
     if(a)add(box,color,a*1.77+.26,h-.31,.05,.54,.48,.04)
   }
   const poles=batch()
   root.add(poles)
   const cloth=new T.PlaneGeometry(1.34,1.11,18,3)
   cloth.translate(.67,2.29,0)
   const banner=new T.Mesh(cloth,new T.MeshBasicMaterial({color:0xffffff,side:T.DoubleSide}))
   root.add(banner)
   const ring=new T.Mesh(new T.RingGeometry(2.9,3.015,72),new T.MeshBasicMaterial({transparent:true,opacity:.93}))
   ring.rotation.x=-Math.PI/2;ring.position.y=.014;root.add(ring)
   const label=document.createElement('button');label.className='army';label.id='unit'+(i+1)
   label.onclick=()=>select(i+1);parent.append(label)
   return {root,ranks,poles,banner,ring,label,count:80}
 })
 const water=waterways(scene,places,units,bridges,sun)
 const close=new T.PerspectiveCamera(39,1,.05,135)
 const key=new T.DirectionalLight(0xffedd4,2.35)
 scene.add(key,key.target)
 key.visible=false
 key.castShadow=true
 key.shadow.mapSize.set(1024,1024)
 Object.assign(key.shadow.camera,{left:-4,right:4,bottom:-4,top:4,near:.1,far:20})
 key.shadow.camera.updateProjectionMatrix()
 key.shadow.bias=-.00025
 key.shadow.normalBias=.004
 r.shadowMap.type=T.PCFShadowMap
 r.shadowMap.autoUpdate=false
 land.receiveShadow=true
 let reviewing=0
 function review(n){
   if(reviewing)units[reviewing-1].finery.visible=false
   reviewing=n
   motes.visible=!n
   key.visible=r.shadowMap.enabled=!!n
   sun.intensity=n?1.15:2.05
   scene.fog.near=n?5.3:71;scene.fog.far=n?21:99
   for(const u of units){
     u.poles.rotation.y=n?u.ranks.rotation.y+Math.PI:0
   }
   if(!n)return
   const u=units[n-1]
   if(!u.finery){
     u.finery=troops(palette[n-1],n-1,true)
     u.ranks.add(u.finery)
   }
   u.finery.visible=true
   u.ranks.traverse(m=>{if(m.isMesh)m.castShadow=m.receiveShadow=true})
   key.target.position.copy(u.root.position)
   key.position.set(-4,6,-4).applyAxisAngle(new T.Vector3(0,1,0),u.ranks.rotation.y).add(u.root.position)
   r.shadowMap.needsUpdate=true
   strength(u)
   close.aspect=cam.right/cam.top
   close.updateProjectionMatrix()
 }
 function strength(u){
   for(const group of [u.ranks,u.finery])if(group)for(const m of group.children){
     if(m.isInstancedMesh)m.count=m.userData.counts[u.count]
   }
 }
 const ray=new T.Raycaster(),ground=new T.Plane(new T.Vector3(0,1,0),0)
 r.domElement.onclick=e=>{
   if(reviewing)return
   const rect=r.domElement.getBoundingClientRect()
   ray.setFromCamera({x:(e.clientX-rect.left)*2/rect.width-1,y:1-(e.clientY-rect.top)*2/rect.height},cam)
   const pt=ray.ray.intersectPlane(ground,new T.Vector3())
   units.forEach((a,i)=>{if(pt&&a.root.position.distanceTo(pt)<3.1)select(i+1)})
 }
 function layout(){
   const w=parent.clientWidth,h=Math.min(parent.clientHeight,w*1.04),span=Math.max(w<650?48:46,24.8*w/h)
   parent.style.setProperty('--margin',Math.max(0,(parent.clientHeight-h)/2)+'px')
   Object.assign(cam,{left:-span/2,right:span/2,top:span*h/w/2,bottom:-span*h/w/2,near:.1,far:180})
   cam.position.set(0,w<650?59:46,w<650?39:53);cam.lookAt(0,0,-1.5);cam.updateProjectionMatrix();cam.updateMatrixWorld()
   r.setSize(w,h)
   close.aspect=w/h;close.updateProjectionMatrix()
   for(const a of units){
     const v=a.root.position.clone();v.y=3.2;v.project(cam)
     a.label.style.left=(1+v.x)*50+'%';a.label.style.top=Math.max(4+(h<240?22:35),(parent.clientHeight-v.y*h)/2)+'px'
   }
 }
 new ResizeObserver(layout).observe(parent);layout()
 const overlay=new T.Group();scene.add(overlay)
 const position=i=>units[i-1].root.position.clone().add(new T.Vector3(0,.65,0))
 function clean(){
   for(const m of overlay.children){m.geometry.dispose();m.material.dispose()}
   overlay.clear()
   for(const a of units){a.motion=a.step=0;a.ranks.position.set(0,0,0);a.ranks.scale.setScalar(1)}
 }
 function link(from,to,color){
   const a=position(from),b=position(to)
   const mid=a.clone().lerp(b,.5);mid.y+=3.3
   const curve=new T.QuadraticBezierCurve3(a,mid,b)
   const ribbon=new T.Mesh(new T.TubeGeometry(curve,28,.053,5,false),new T.MeshBasicMaterial({color,transparent:true,opacity:.9}))
   overlay.add(ribbon)
 }
 function draw(players,eligible,chosen,focus){
   clean()
   units.forEach((u,i)=>{
     const p=players[i],n=i+1
     const alive=!p.dead
     if(!u.leader||u.identity!==p.general){
       if(u.leader){
         u.ranks.remove(u.leader)
         u.leader.release()
       }
       u.identity=p.general
       u.leader=cavalry(p.general||'',palette[i],i)
       u.ranks.add(u.leader)
       standard(u,palette[i],p.general||'軍')
     }
     u.ranks.visible=u.banner.visible=u.poles.visible=alive
     u.count=alive?Math.min(80,Math.max(5,Math.round(80*p.hp/Math.max(1,p.maxHp)))):0
     strength(u)
     const target=chosen.includes(n)
     u.ring.visible=target||eligible.includes(n)||focus===n
     u.ring.material.color.set(target?0xffcf5e:eligible.includes(n)?0x9dffe9:0xffefc4)
     if(target&&n!==1)link(1,n,0xffdb75)
   })
 }
 let finish=null
 const skip=()=>finish?.()
 function animate(e,duration){
   skip();clean()
   const from=e.source||e.seat,targets=Array.isArray(e.targets)?e.targets:[]
   if(!from)return Promise.resolve()
   const rain=e.card==='archery_attack',rush=e.card==='savage_assault'
   const origin=position(from),moving=[]
   const sparks=e.type==='health'||e.type==='replacement'||e.type==='response'
   const flame=e.card==='fire_attack'||e.card==='fire__slash'
   const global=(rain||rush)&&e.type==='card'
   const hits=sparks?[from]:[...targets]
   if(global){
     const others=units.map((u,i)=>i+1).filter(n=>n!==from&&units[n-1].ranks.visible)
     const seats=hits.length?hits.filter(n=>others.includes(n)):others
     moving.push(massEffect(overlay,origin,seats.map(position),rain,rand))
   }
   if(e.card?.endsWith('slash')&&targets[0]){
     const delta=position(targets[0]).sub(origin).normalize()
     moving.push(t=>{const u=units[from-1];u.motion=Math.sin(t*Math.PI);u.step=t*Math.PI*4;u.ranks.position.copy(delta).multiplyScalar(2.2*u.motion)})
   }
   if(e.type==='replacement')moving.push(t=>units[from-1].ranks.scale.setScalar(.3+.7*t))
   if(!hits.length&&!global)hits.push(from)
   const colors=sparks?(e.type==='health'&&e.delta<0?[0xff4727,0xffad46]:[0xb1f7d5,0xe9ffd6]):flame?[0xff4c1e,0xffb334]:[0xffda78,0xfff5ce]
   if(!global)for(const to of hits){
     const dest=position(to)
     if(to!==from&&!rain&&!rush)link(from,to,0xffde8c)
     const total=flame?75:17
     const mesh=new T.InstancedMesh(new T.IcosahedronGeometry(.1),new T.MeshBasicMaterial({transparent:true}),total)
     overlay.add(mesh)
     const scatter=Array.from({length:total},(_,i)=>{
       mesh.setColorAt(i,new T.Color(colors[i%2]))
       return [rand()-.5,rand()-.5,rand()]
     })
     moving.push(t=>{
       mesh.material.opacity=Math.min(1,(1-t)*4)
       scatter.forEach(([x,z,j],i)=>{
         const f=clamp((t-j*.22)/.78)
         const q=dummy.position.copy(origin).lerp(dest,f)
         dummy.rotation.set(0,0,0);dummy.scale.setScalar(1)
         if(sparks||flame||to===from){q.copy(dest);q.x+=x*4;q.z+=z*3;q.y+=f*(2+j*2);dummy.scale.setScalar(flame?3*(1-f):1)}
         else{q.y+=6.6*f*(1-f)+x*.4;q.z+=z*.4}
         dummy.updateMatrix();mesh.setMatrixAt(i,dummy.matrix)
       })
       mesh.instanceMatrix.needsUpdate=true
     })
     mesh.frustumCulled=false
   }
   return new Promise(resolve=>{
     const begin=performance.now()
     let id
     finish=()=>{cancelAnimationFrame(id);clean();finish=null;resolve()}
     function frame(now){
       const t=clamp((now-begin)/duration)
       moving.forEach(fn=>fn(t))
       if(t===1)finish()
       else id=requestAnimationFrame(frame)
     }
     id=requestAnimationFrame(frame)
   })
 }
 let last=0
 r.setAnimationLoop(now=>{
   if(!finish&&now-last<46)return
   last=now;water.tick(now,reviewing)
   motes.position.set(Math.sin(now*.00021)*3,Math.sin(now*.0009)*.4,Math.cos(now*.00032))
   waves.forEach(([x,z,o],i)=>{
     dummy.rotation.set(0,0,0)
     dummy.position.set(x+Math.sin(now*.00063+o)*1.6,.069,z+.45*Math.sin(x*.34))
     dummy.scale.set(.035+.36*Math.pow(Math.sin(now*.0014+o),6),.01,.022)
     dummy.updateMatrix();glints.setMatrixAt(i,dummy.matrix)
   })
   glints.instanceMatrix.needsUpdate=true
   units.forEach((u,i)=>{
     const a=u.banner.geometry.attributes.position
     for(let k=0;k<a.count;k++){
       const x=a.getX(k)
       a.setZ(k,x*.095*Math.sin(x*6-now*.004+i+a.getY(k)*.9))
     }
     a.needsUpdate=true
     u.banner.rotation.y=u.poles.rotation.y+Math.sin(now*.002+i)*.14
     moveRanks(u,now,reviewing===i+1)
     if(u.leader)u.leader.poseAt(now,u.motion,u.step)
   })
   if(reviewing){
     const u=units[reviewing-1],angle=u.ranks.rotation.y
     const local=(x,y,z)=>new T.Vector3(x,y,z).applyAxisAngle(new T.Vector3(0,1,0),angle).add(u.root.position)
     close.position.copy(local(2.12+.38*Math.sin(now*.00038),1.29,-(close.aspect<1.3?6.6:5.48)))
     close.lookAt(local(close.aspect>1.7?-.44:0,.77,-1.91))
     r.render(scene,close)
   }else r.render(scene,cam)
 })
 return {units,draw,animate,skip,review,weather:water.update}
}






