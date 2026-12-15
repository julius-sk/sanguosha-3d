import * as T from 'three'

// Ornament shared by the front two ranks. The canvas is a diffuse and relief map.
function emblem(color){
 const c=document.createElement('canvas');c.width=c.height=384
 const g=c.getContext('2d')
 g.translate(192,192)
 const ring=(r,w,col)=>{g.strokeStyle=col;g.lineWidth=w;g.beginPath();g.arc(0,0,r,0,Math.PI*2);g.stroke()}
 g.fillStyle='#'+color.toString(16).padStart(6,'0');g.fillRect(-192,-192,384,384)
 const gold='#d2ab68'
 ring(142,56,'#271f1d');ring(174,8,gold);ring(112,5,gold)
 for(let i=0;i<20;i++){
   g.rotate(Math.PI/10)
   g.strokeStyle=gold;g.lineWidth=5
   g.beginPath();g.moveTo(-22,-123);g.lineTo(-22,-160);g.lineTo(15,-160);g.lineTo(15,-132);g.lineTo(-8,-132);g.lineTo(-8,-146);g.stroke()
 }
 for(let i=0;i<8;i++){
   g.rotate(Math.PI/4)
   g.fillStyle=gold
   g.beginPath();g.moveTo(-16,-35);g.quadraticCurveTo(-46,-78,0,-103);g.quadraticCurveTo(-13,-67,24,-58);g.lineTo(15,-32);g.fill()
 }
 ring(43,8,'#322316')
 for(let i=0;i<530;i++){
   g.fillStyle=i%2?'#ffefd515':'#2011102a'
   g.fillRect(Math.sin(i*103)*183,Math.sin(i*365)*185,1,19+i%39)
 }
 const tex=new T.CanvasTexture(c);tex.colorSpace=T.SRGBColorSpace
 return new T.MeshStandardMaterial({map:tex,bumpMap:tex,bumpScale:.003,roughness:.62,metalness:.27,side:T.DoubleSide})
}
const shields=new Map()
export const roundel=new T.CircleGeometry(.5,28)
export function dress(group,color,armor){
 for(const m of group.children){
   if(m.geometry===roundel){
     if(!shields.has(color))shields.set(color,emblem(color))
     m.material=shields.get(color)
   }else m.material=armor
   m.userData.rest=m.instanceMatrix.array.slice()
   m.instanceMatrix.setUsage(T.DynamicDrawUsage)
 }
}
const local=new T.Matrix4(),rotate=new T.Matrix4()
function pivot(x,y,z,axis,a){
 if(axis===0)rotate.makeRotationX(a)
 else if(axis===1)rotate.makeRotationY(a)
 else rotate.makeRotationZ(a)
 const m=rotate.elements
 rotate.setPosition(x-m[0]*x-m[4]*y-m[8]*z,y-m[1]*x-m[5]*y-m[9]*z,z-m[2]*x-m[6]*y-m[10]*z)
 return rotate
}
export function moveRanks(unit,time,inspect){
 const stride=unit.motion||0
 if(!inspect&&!stride&&!unit.lastMove)return
 unit.lastMove=inspect||!!stride
 for(const group of [unit.ranks,unit.finery]){
   if(!group||!group.visible)continue
   for(const mesh of group.children){
     if(!mesh.isInstancedMesh)continue
     const {rest,counts}=mesh.userData
     if(!unit.lastMove){mesh.instanceMatrix.array.set(rest);mesh.instanceMatrix.needsUpdate=true;continue}
     for(let j=0;j<unit.count;j++){
       const x=(j%10-4.5)*.484,z=(Math.floor(j/10)-3.5)*.51
       const phase=time*.0017+j*4.37
       const step=(unit.step||0)-j*.122
       const yaw=.083*Math.sin(.67*phase)+.042*Math.cos(phase*1.4)
       const lift=.005*Math.sin(phase)+stride*.033*Math.abs(Math.cos(step))
       for(let k=counts[j];k<counts[j+1];k++){
         const h=rest[k*16+13],dx=rest[k*16+12]-x
         if(h<.015)continue
         local.fromArray(rest,k*16)
         if(h<.16){
           const leg=dx<0?-1:1
           local.premultiply(pivot(x,.227,z,0,leg*.56*stride*Math.sin(step)))
           local.elements[13]+=.043*stride*Math.max(0,leg*Math.cos(step))
         }else{
           const head=h>.54&&h<.79&&Math.abs(dx)<.098
           if(head)local.premultiply(pivot(x,.54,z,1,yaw*1.8))
           local.premultiply(pivot(x,.27,z,1,yaw))
           local.premultiply(pivot(x,.25,z,2,.022*Math.sin(phase*.72)+stride*.06*Math.sin(step)))
           local.elements[13]+=lift
         }
         mesh.setMatrixAt(k,local)
       }
     }
     mesh.instanceMatrix.needsUpdate=true
   }
 }
}
