import * as T from 'three'
const scene=new T.Scene(),cam=new T.OrthographicCamera(),r=new T.WebGLRenderer({antialias:true})
document.body.prepend(r.domElement)
r.setPixelRatio(Math.min(devicePixelRatio,1.6))
scene.background=new T.Color(0xc8c7ae)
scene.fog=new T.FogExp2(0xcaccb6,.005)
scene.add(new T.HemisphereLight(0xfff5de,0x827668,1.7))
const sun=new T.DirectionalLight(0xffe1ab,2.25)
sun.position.set(-12,18,6);scene.add(sun)
let seed=42
const rand=()=> (seed=seed*16807%2147483647)/2147483647
const box=new T.BoxGeometry(),cone=new T.ConeGeometry(.5,1,7),rock=new T.DodecahedronGeometry(.5),disk=new T.CircleGeometry(.5,10)
const batches=new Map(),dummy=new T.Object3D()
function part(geo,color,x,y,z,w,h,d,rx=0,ry=0,rz=0){
 if(!batches.has(geo))batches.set(geo,[])
 dummy.position.set(x,y,z);dummy.scale.set(w,h,d);dummy.rotation.set(rx,ry,rz);dummy.updateMatrix()
 batches.get(geo).push([dummy.matrix.clone(),new T.Color(color)])
}
function group(){
 const g=new T.Group()
 for(const [geo,list] of batches){
 const m=new T.InstancedMesh(geo,new T.MeshStandardMaterial({flatShading:true}),list.length)
 list.forEach(([mat,c],j)=>{m.setMatrixAt(j,mat);m.setColorAt(j,c)})
 g.add(m)}
 batches.clear();scene.add(g);return g
}
function shadow(x,z,s){part(disk,0x495138,x,.024,z,s,s*.46,1,-Math.PI/2)}
function soldier(x,z,c,dir){
 shadow(x+.22,z,.93)
 part(box,c,x,.44,z,.42,.58,.32)
 for(let s of [-1,1])part(box,0x272731,x+s*.12,.15,z,.13,.3,.17)
 part(box,0x35343a,x,.65,z,.56,.17,.35)
 part(box,0xd59c6e,x,.83,z,.27,.24,.26)
 part(cone,0x333640,x,1,z,.53,.28,.53)
 part(box,0x563f28,x+.31,.86,z+dir*.13,.037,1.6,.037,dir*.16)
 part(cone,0xeee0c9,x+.31,1.73,z+dir*.27,.11,.34,.11,dir*.16)
}
export {scene,cam,r,rand,box,cone,rock,disk,part,group,shadow,soldier}
