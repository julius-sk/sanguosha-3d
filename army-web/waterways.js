import * as T from 'three'
export function waterways(scene,places,units,bridges,sun){
 const bank=new T.Group(),pool=new T.Group(),trees=new T.Group()
 const circle=new T.CircleGeometry(1,48),rock=new T.DodecahedronGeometry(1),pine=new T.ConeGeometry(1,1,8)
 function part(group,geo,color,x,y,z,w,h,d){
   const mesh=new T.Mesh(geo,new T.MeshLambertMaterial({color,flatShading:true}))
   mesh.position.set(x,y,z);mesh.scale.set(w,h,d);group.add(mesh)
   return mesh
 }
 function disk(group,color,height,x,z,w,d){
   part(group,circle,color,x,height,z,w,d,1).rotation.x=-Math.PI/2
 }
 disk(bank,0xcdad76,.014,0,0,4.2,3.56)
 disk(pool,0x88aaa0,.066,0,0,4.13,3.54)
 disk(pool,0x427f83,.071,0,0,3.94,3.37)
 disk(pool,0x326c74,.074,0,0,3.67,3.1)
 for(let i=0;i<32;i++){
   const a=i*2.4,r=Math.sqrt((i+.5)/32)
   disk(pool,i%4?0x74a8a3:0xe5d6ad,.076+i*.00003,Math.cos(a)*3.7*r,Math.sin(a)*3*r,.12+i%5*.043,.018)
 }
 for(let i=0;i<14;i++){
   const a=i*2.4,x=Math.cos(a)*3.73,z=Math.sin(a)*3.1
   part(bank,rock,0x887e68,x,.038,z,.22,.08+i%4*.05,.25)
   if(Math.abs(x)>2.65||Math.abs(z)>2.7){
     for(let j=0;j<3;j++)part(trees,pine,[0x213e27,0x345536,0x69733b][j],x,.57+j*.35,z,.63-j*.1,1.33,.65-j*.1)
   }
 }
 disk(trees,0x586539,.014,0,0,3.78,3.26)
 const rim=new T.CircleGeometry(1,96)
 const p=rim.attributes.position
 for(let i=1;i<p.count;i++){
   const a=(i-1)*Math.PI/48,scale=1+.045*Math.sin(a*5)+.036*Math.cos(a*9)+.018*Math.sin(a*19)
   p.setXY(i,Math.cos(a)*scale,Math.sin(a)*scale)
 }
 for(const g of [bank,pool,trees])for(const m of g.children)if(m.geometry===circle&&m.scale.x>2)m.geometry=rim
 function combine(group){
   const byGeometry=new Map()
   for(const mesh of group.children){
     if(!byGeometry.has(mesh.geometry))byGeometry.set(mesh.geometry,[])
     byGeometry.get(mesh.geometry).push(mesh)
   }
   group.clear()
   for(const [geo,batch] of byGeometry){
     const mesh=new T.InstancedMesh(geo,new T.MeshLambertMaterial({flatShading:true}),batch.length)
     batch.forEach((part,i)=>{
       part.updateMatrix()
       mesh.setMatrixAt(i,part.matrix)
       mesh.setColorAt(i,part.material.color)
       part.material.dispose()
     })
     group.add(mesh)
   }
 }
 for(const g of [bank,pool,trees])combine(g)
 const lake=new T.Group()
 for(const [w,d,h,c] of [[7.4,4.67,.021,0xc3ab7f],[7.14,4.45,.061,0x659692],[6.83,4.22,.064,0x386f76],[5.92,3.41,.068,0x295766]]){
   part(lake,rim,c,0,h,0,w,d,1).rotation.x=-Math.PI/2
 }
 for(let i=0;i<150;i++){
   const a=i*2.4,d=Math.sqrt(i/150)
   disk(lake,i%5?0x548989:0xa6c4b2,.071+i*.00002,Math.cos(a)*d*6.4,Math.sin(a)*d*4,.05+.23*(i%4)/4,.018)
 }
 combine(lake);scene.add(lake);lake.visible=false
 const areas=places.map(([x,z],i)=>{
   const set=[bank.clone(),pool.clone(),trees.clone()]
   set.forEach(o=>{o.visible=false;o.position.set(x,0,z);scene.add(o)})
   const inlet=new T.Group()
   if(z){
     for(let j=0;j<31;j++){
       const t=j/30
       const origin=i===3||i===7?Math.sign(x)*16.7:x*.74;const x0=origin*(1-t)+x*t+Math.sin(t*6.28)*.88
       const w=1.32-.55*Math.sin(Math.PI*t)+.095*Math.cos(t*21)
       disk(inlet,0xb0b487,.022,x0,z*t,w+.22,.53)
       disk(inlet,0x548887,.045,x0,z*t,w,.47)
       disk(inlet,0x366e76,.053,x0,z*t,w*.72,.39)
     }
   }
   combine(inlet);inlet.visible=false;scene.add(inlet);set.push(inlet)
   const levee=new T.Group()
   for(let k=0;k<30;k++){
     const a=Math.atan2(-z,-x)+(k-15)*.043
     part(levee,rock,k%3===0?0x9d9077:0x706c5e,x+4.06*Math.cos(a),.045,z+3.73*Math.sin(a),.29,.24+.09*Math.cos(k*3),.23)
   }
   combine(levee);levee.visible=false;scene.add(levee);set.push(levee)
   return set
 })
 const drops=new Float32Array(650*6)
 for(let i=0;i<650;i++){
   const j=6*i
   drops[j]=Math.sin(i*777)*28;drops[j+1]=i%31*.43;drops[j+2]=Math.sin(i*387.7)*18
   drops[j+3]=drops[j]+.09;drops[j+4]=drops[j+1]-.54;drops[j+5]=drops[j+2]
 }
 const geo=new T.BufferGeometry()
 geo.setAttribute('position',new T.BufferAttribute(drops,3))
 const rain=new T.LineSegments(geo,new T.LineBasicMaterial({color:0xc5e4fa,transparent:true,opacity:.47,depthWrite:false}))
 rain.visible=false;scene.add(rain)
 let state
 function update(t){
   state=t
   bridges[0].visible=!t||t.map[2].name==='桥面'
   bridges[1].visible=!t||t.map[6].name==='桥面'
   lake.visible=t?.id==='lake'
   bridges[2].scale.z=lake.visible?1.68:1
   sun.color.set(t?.rain?0xa6c6df:0xffe1a5)
   scene.fog.color.set(t?.rain?0x98b1bc:0xe8dab7)
   areas.forEach(([bank,pool,trees,inlet,levee],i)=>{
     const tile=t?.map[i]
     bank.visible=tile?.name==='滩地'
     pool.visible=tile?.name==='浅水'
     inlet.visible=tile?.shore==='river'||(!tile?.shore&&pool.visible)
     inlet.scale.z=pool.visible?1:.57
     units[i].ring.position.y=pool.visible?.051:.014
     levee.visible=tile?.shore==='dike'
     trees.visible=tile?.name==='林地'
     units[i].root.position.y=(i===2&&bridges[0].visible||i===6&&bridges[1].visible)?.205:pool.visible?.049:.027
   })
 }
 function tick(now,review){
   areas.forEach((a,i)=>{a[2].visible=review!==i+1&&state?.map[i].name==='林地'})
   rain.visible=!!state?.rain&&!review
   if(!rain.visible)return
   for(let j=1;j<drops.length;j+=6){
     drops[j]=(13.33+(j*7.17-now*.012)%13.33)%13.33
     drops[j+3]=drops[j]-.54
   }
   geo.attributes.position.needsUpdate=true
 }
 return {update,tick}
}




