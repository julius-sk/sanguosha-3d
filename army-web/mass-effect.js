import * as T from 'three'
const clamp=x=>Math.max(0,Math.min(1,x))
const up=new T.Vector3(0,1,0)

export function massEffect(overlay,origin,goals,rain,rand){
 const dummy=new T.Object3D(),dir=new T.Vector3()
 function group(geo,count,color,opacity=1,lit=false){
   const mesh=new T.InstancedMesh(geo,lit?new T.MeshStandardMaterial({color,flatShading:true,transparent:true}):new T.MeshBasicMaterial({color,transparent:true,opacity,depthWrite:false}),count)
   mesh.frustumCulled=false
   overlay.add(mesh)
   return mesh
 }
 function put(mesh,i){
   dummy.updateMatrix()
   mesh.setMatrixAt(i,dummy.matrix)
 }
 if(rain){
   const paths=goals.flatMap(dest=>Array.from({length:30},(_,i)=>{
     const start=origin.clone().add(new T.Vector3(rand()*3-1.5,0,rand()*2-1))
     const end=dest.clone().add(new T.Vector3(rand()*4.6-2.3,0,rand()*3.6-1.8))
     return {start,end,h:3.6+rand()*2.4,delay:Math.floor(i/10)*.135+rand()*.09}
   }))
   const trails=group(new T.CylinderGeometry(.042,.003,1,5),paths.length,0xffbd46,.79)
   const tips=group(new T.ConeGeometry(.085,.37,5),paths.length,0xfff6cd)
   return t=>{
     paths.forEach(({start,end,h,delay},i)=>{
       const f=clamp((t-delay)/.64)
       const size=Math.min(1,f*12,(1-f)*12)
       dummy.position.copy(start).lerp(end,f)
       dummy.position.y+=4*h*f*(1-f)
       dir.subVectors(end,start);dir.y+=4*h*(1-2*f)
       const length=Math.min(3,dir.length()*.135)*size
       dir.normalize()
       dummy.quaternion.setFromUnitVectors(up,dir)
       dummy.scale.setScalar(size);put(tips,i)
       dummy.position.addScaledVector(dir,-length*.5)
       dummy.scale.set(size,length,size);put(trails,i)
     })
     tips.instanceMatrix.needsUpdate=trails.instanceMatrix.needsUpdate=true
   }
 }
 // Local +Z faces the destination. Each animal has four independently animated legs.
 const herd=goals.flatMap(dest=>[-1,0,1].map(lane=>{
   const axis=dest.clone().sub(origin);axis.y=0;axis.normalize()
   const side=new T.Vector3(axis.z,0,-axis.x)
   const end=dest.clone().addScaledVector(side,lane*1.76)
   end.y-=.59
   return {end,axis,side,yaw:Math.atan2(axis.x,axis.z),delay:Math.abs(lane)*.11+rand()*.07}
 }))
 const parts=[
   [0,1,0,1.28,1.22,1.92,0x4b5158],
   [0,1.37,-.09,1.38,.78,1.32,0x9b3522],
   [0,1.54,-.09,1.43,.53,1.36,0xe8a545],
   [0,1.61,-.09,1.46,.49,1.22,0xa52e21],
   [0,1.16,.87,1.04,1.1,1.04,0x777671],
   [0,.86,1.31,.26,1.02,.29,0x646267,.21],
   [0,1.52,1.14,.48,.46,.36,0xe5a33f]
 ]
 for(const s of [-1,1]){
   parts.push([s*.51,1.21,.72,.54,1,.57,0x454652],[s*.245,.84,1.43,.13,.14,.81,0xffe4ae,-.27])
   for(const z of [-1,1])parts.push([s*.37,.43,z*.49,.41,.9,.44,0x45454a,0,s*z])
 }
 const bodies=group(new T.DodecahedronGeometry(.55),parts.length*herd.length,0xffffff,1,true)
 const shadows=group(new T.CircleGeometry(.5,14),herd.length,0x33271f,.47)
 const dust=group(new T.IcosahedronGeometry(.5),herd.length*12,0xf4ca88,.31)
 const cloud=Array.from({length:dust.count},()=>[rand()-.5,rand()])
 herd.forEach((_,i)=>parts.forEach((p,j)=>bodies.setColorAt(i*parts.length+j,new T.Color(p[6]))))
 const base=new T.Vector3()
 return t=>{
   const fade=clamp((1-t)*6)
   dust.material.opacity=.31*fade
   bodies.material.opacity=fade
   shadows.material.opacity=.47*fade
   herd.forEach(({axis,side,yaw,end,delay},i)=>{
     const f=clamp((t-delay)/.82),stride=Math.sin(f*27),size=clamp(f*8)
     base.copy(end).addScaledVector(axis,-8*(1-f))
     dummy.position.copy(base);dummy.position.y=.23
     dummy.rotation.set(-Math.PI/2,yaw,0,'YXZ');dummy.scale.set(1.6*size,2.38*size,1);put(shadows,i)
     parts.forEach(([x,y,z,w,h,d,c,tilt=0,leg=0],j)=>{
       dummy.position.copy(base).addScaledVector(side,x).addScaledVector(axis,z+leg*stride*.16)
       dummy.position.y+=y+Math.abs(stride)*.09+Math.max(0,leg*stride)*.17
       dummy.rotation.set(tilt+leg*stride*.3,yaw,0,'YXZ')
       dummy.scale.set(w,h,d).multiplyScalar(size)
       put(bodies,i*parts.length+j)
     })
     for(let k=i*12;k<i*12+12;k++){
       const [x,offset]=cloud[k],age=(f*3+offset)%1
       dummy.position.copy(base).addScaledVector(axis,-.6-age*3).addScaledVector(side,x*(1+age*2))
       dummy.position.y+=age*.85
       dummy.scale.setScalar(size*Math.sin(age*Math.PI)*1.25)
       put(dust,k)
     }
   })
   shadows.instanceMatrix.needsUpdate=bodies.instanceMatrix.needsUpdate=dust.instanceMatrix.needsUpdate=true
 }
}

