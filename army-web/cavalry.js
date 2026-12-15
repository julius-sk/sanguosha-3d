import * as T from 'three'

// All profile samples use [height, longitudinal center, half width, half depth, lateral center].
// The horse faces -Z. Bones are specified in bind space.
export function cavalry(name,color,seat){
 const bones=[],centers=[],v=[],rgb=[],indices=[],weights=[],joints=[],finish=[]
 function bone(parent,y,z,x=0){
   const b=new T.Bone(),p=new T.Vector3(x,y,z)
   centers.push(p);bones.push(b);b.position.copy(p)
   if(parent!=null){bones[parent].add(b);b.position.sub(centers[parent])}
   return bones.length-1
 }
 const base=bone(null,0,0),body=bone(base,.56,0),neck=bone(body,.69,-.29),head=bone(neck,1.03,-.52)
 const tail=bone(body,.69,.48),seatBone=bone(body,.8,0),spine=bone(seatBone,.91,0),face=bone(spine,1.15,-.03)
 const cloth=bone(spine,1.12,.09),tuft=bone(face,1.38,0)
 const legs=[]
 let seed=seat+123
 function noise(){seed=seed*16807%2147483647;return seed/2147483647}
 const gold=0xc79a51,light=0xe7cb8a,black=0x181517,hide=0x392320,iron=0x242c36
 const silver=/周瑜|马超|赵云|吕蒙/.test(name),lady=/貂蝉|甄姬|大乔|孙尚香|黄月英/.test(name)
 const scholar=/司马懿|诸葛亮|陆逊|郭嘉|华佗|黄月英/.test(name)
 const beard=!silver&&!lady&&!/吕布|陆逊|郭嘉/.test(name)
 const steel=silver?0x96a6b2:lady?0x875139:0x404852,skin=0xc28d65
 const bay=name==='吕布'||name==='关羽'?0x84361e:[0x643421,0x302326,0x512a1b,0xc7b495][seat%4]
 const c=new T.Color()
 function point(x,y,z,tint,col,b){
   const [a,d,w]=Array.isArray(b)?b:[b,0,0]
   v.push(x,y,z)
   c.set(col).multiplyScalar(tint*(.93+.14*noise()))
   rgb.push(c.r,c.g,c.b);joints.push(a,d,0,0);weights.push(1-w,w,0,0)
   finish.push(col===gold||col===light||col===steel||col===iron?1:0)
 }
 function strip(start,n){
   for(let i=0;i<n;i++){
     const a=start+i,b=start+(i+1)%n
     indices.push(a,a+n,b,b,a+n,b+n)
   }
 }
 function shape(b,col,rows,n=16){
   for(let j=0;j<rows.length;j++){
     const [y,z,w,r,x=0,bind=b]=rows[j],start=v.length/3
     for(let i=0;i<n;i++){
       const a=i*Math.PI*2/n
       point(x+Math.cos(a)*w,y,z+Math.sin(a)*r,.68+.36*j/(rows.length-1),col,bind)
     }
     if(j)strip(start-n,n)
   }
 }
 function bead(b,col,x,y,z,w,h,d,n=10){
   shape(b,col,[-1,-.72,0,.72,1].map(k=>[y+h*k,z,w*Math.sqrt(1-k*k),d*Math.sqrt(1-k*k),x]),n)
 }
 function cord(b,col,r,points,n=6){
   let normal
   const path=points.map(p=>new T.Vector3(...p))
   path.forEach((p,i)=>{
     const t=path[Math.min(i+1,path.length-1)].clone().sub(path[Math.max(0,i-1)]).normalize()
     if(!normal)normal=Math.abs(t.x)<.8?new T.Vector3(1,0,0):new T.Vector3(0,0,1)
     const side=normal.clone().cross(t).normalize()
     normal=t.clone().cross(side).normalize()
     const start=v.length/3
     for(let k=0;k<n;k++){
       const a=k*Math.PI*2/n,l=r*(points[i][3]??1)
       const pos=p.clone().addScaledVector(normal,l*Math.cos(a)).addScaledVector(side,l*Math.sin(a))
       point(pos.x,pos.y,pos.z,1,col,points[i][4]??b)
     }
     if(i)strip(start-n,n)
   })
 }
 // Barrel, withers, haunches and arched neck.
 shape(body,bay,[[.356,-.08,0,0],[.39,-.056,.124,.282],[.45,.006,.176,.449],[.56,.01,.199,.514],[.671,.027,.183,.496],[.725,.044,.151,.448],[.755,.035,.089,.342],[.77,.03,0,0]],28)
 shape(neck,bay,[[.43,-.269,.11,.12,0,body],[.57,-.299,.175,.21,0,[body,neck,.3]],[.707,-.337,.157,.227,0,[body,neck,.65]],[.81,-.382,.132,.182],[.921,-.431,.105,.142],[1.02,-.482,.082,.105],[1.076,-.531,.052,.062,0,head],[1.08,-.535,0,0,0,head]],20)
 shape(head,bay,[[.752,-.769,0,0],[.769,-.762,.066,.073],[.813,-.736,.074,.094],[.881,-.678,.068,.105],[.937,-.616,.097,.138],[.988,-.589,.109,.127],[1.039,-.571,.098,.097],[1.08,-.555,.077,.076],[1.096,-.554,0,0]],20)
 shape(head,0x302427,[[.749,-.777,0,0],[.758,-.775,.055,.063],[.783,-.769,.071,.08],[.813,-.751,.069,.087]],16)
 for(let j=0;j<22;j++){
   const t=j/21,y=1.078-.338*t,z=-.494+.373*t
   cord(neck,black,.018,[[0,y,z],[.017,y+.046,z+.036],[.065,y-.026,z+.053],[.09,y-.098,z+.04,.04]])
 }
 for(let j=0;j<15;j++){
   const x=(noise()-.5)*.12
   cord(tail,black,.022,[[x,.692,.439],[x,.622,.571],[x*1.3,.378,.59],[x*1.6,.174+noise()*.07,.662],[x*1.78,.102+noise()*.08,.721,.03]])
 }
 for(const s of [-1,1]){
   shape(head,bay,[[1.04,-.532,.031,.032,s*.051],[1.102,-.516,.027,.037,s*.063],[1.159,-.514,.014,.017,s*.081],[1.182,-.519,0,0,s*.087]],10)
   bead(head,black,s*.093,.982,-.649,.018,.014,.026)
   bead(head,0xf4debd,s*.11,.987,-.655,.003,.004,.004)
   bead(head,black,s*.057,.807,-.798,.014,.012,.023)
   cord(head,hide,.012,[[s*.074,1.07,-.55],[s*.111,.978,-.609],[s*.094,.916,-.664],[s*.072,.831,-.738]])
   cord(head,gold,.006,[[s*.074,.829,-.736],[s*.052,.847,-.821],[0,.857,-.825]])
   cord(head,gold,.007,[[s*.104,1.014,-.594],[s*.078,1.032,-.641],[0,1.023,-.681]])
   bead(head,gold,s*.087,.846,-.732,.01,.025,.025)
   cord(head,hide,.006,[[s*.087,.846,-.732],[s*.153,.836,-.49,1,neck],[s*.177,.93,-.324,1,[neck,spine,.6]],[s*.103,1.005,-.257,1,spine]])
   for(const rear of [false,true]){
     const x=s*.116,z=(rear?.316:-.309)+s*.028
     const hip=bone(body,.574,z,x),knee=bone(hip,.295,z+(rear?.102:-.006),x),ankle=bone(knee,.113,z+.024,x)
     legs.push({hip,knee,ankle,rear,s})
     const rows=rear?[[.268,.105,.038,.037],[.323,.088,.052,.062],[.412,.005,.066,.111],[.493,-.031,.088,.151],[.6,.009,.101,.163],[.707,.029,.086,.145],[.766,.038,.05,.094],[.783,.04,0,0]]:[[.263,.005,.033,.035],[.311,-.007,.042,.048],[.388,.033,.054,.071],[.486,.049,.076,.104],[.597,-.006,.084,.12],[.681,.014,.065,.102],[.714,.01,0,0]]
     shape(hip,bay,rows.map(([y,d,a,b])=>[y,z+d,a,b,x,y<.32?[hip,knee,.45]:y>.57?body:hip]))
     shape(knee,0x362422,[[.091,z+.021,.026,.028,x,ankle],[.123,z+.036,.033,.037,x,[ankle,knee,.6]],[.181,z+(rear?.057:.018),.023,.026,x],[.261,z+(rear?.096:.006),.028,.029,x],[.294,z+(rear?.102:-.006),.039,.043,x,[knee,hip,.55]]])
     shape(ankle,black,[[.005,z-.006,0,0,x],[.006,z-.006,.045,.061,x],[.052,z+.006,.036,.045,x],[.074,z+.01,.026,.03,x],[.117,z+.03,.027,.026,x]])
   }
 }
 bead(body,color,0,.67,.035,.226,.127,.302)
 bead(body,hide,0,.764,.068,.187,.082,.218)
 for(const s of [-1,1]){
   for(let i=0;i<10;i++){
     const z=-.17+i*.049
     cord(body,color,.029,[[s*.138,.736,z],[s*.207,.633,z],[s*.214,.477,z]])
     bead(body,gold,s*.237,.493,z,.006,.009,.009,7)
   }
   cord(body,gold,.009,[[s*.235,.461,-.2],[s*.24,.451,.04],[s*.232,.462,.302]])
   cord(seatBone,iron,.075,[[s*.085,.812,.059],[s*.17,.782,-.035],[s*.214,.695,-.148,.82]])
   cord(seatBone,hide,.052,[[s*.214,.717,-.154],[s*.222,.573,-.078,.88],[s*.225,.467,-.055,.63]])
   bead(seatBone,black,s*.223,.456,-.105,.046,.035,.099)
   cord(seatBone,gold,.009,[[s*.203,.712,-.102],[s*.268,.437,-.103],[s*.222,.42,-.103],[s*.187,.433,-.103]])
   for(let k=0;k<4;k++)cord(seatBone,k===3?gold:steel,.016,[[s*.109,.919-.034*k,.081],[s*(.17+.017*k),.868-.036*k,-.011],[s*.196,.838-.031*k,-.133]])
 }
 // Mantle, lamellar cuirass, overlapping shoulder guards and collar.
 for(let i=-10;i<=10;i++){
   const x=i/10
   cord(cloth,Math.abs(i)===10?gold:color,.022,[[x*.148,1.131,.051],[x*.179,1.032,.132],[x*.186,.878,.276],[x*.198,.761,.493-.036*x*x],[x*.216,.586+.064*x*x,.56+.019*Math.cos(i*2)]])
 }
 shape(spine,iron,[[.793,0,.129,.125],[.904,0,.115,.091],[1.063,-.018,.152,.104],[1.124,-.012,.151,.089],[1.165,-.022,.057,.062]])
 for(let j=0;j<7;j++){
   const y=.889+j*.034,w=.125+j*.005
   for(let k=-7;k<=7;k++){
     const a=k*.215
     const x=w*Math.sin(a),z=-.014-.1*Math.cos(a)
     shape(spine,j===1?hide:steel,[[y,z,.018,.014,x],[y+.026,z+.007,.018,.014,x],[y+.037,z+.014,.015,.009,x]],7)
     if(k%2===0)bead(spine,gold,x,y+.012,z-.013,.0035,.0035,.0035,5)
   }
 }
 for(const s of [-1,1]){
   cord(spine,iron,.048,[[s*.149,1.093,-.028],[s*.187,.959,-.071],[s*.112,1.003,-.229,.65]])
   cord(spine,hide,.041,[[s*.181,.968,-.101],[s*.143,.996,-.194,.8]])
   bead(spine,skin,s*.105,1.004,-.249,.033,.032,.052)
   for(let j=0;j<5;j++){
     const y=1.14-.027*j,x=s*(.14+j*.013)
     shape(spine,steel,[[y-.034,-.014,.078,.103,x],[y-.011,-.014,.073,.1,x],[y+.019,-.014,.044,.061,x],[y+.026,-.014,0,0,x]])
     cord(spine,j===0?light:gold,.004,[[x-s*.044,y-.034,-.102],[x+s*.026,y-.034,-.112],[x+s*.077,y-.034,-.015],[x+s*.038,y-.034,.067]])
   }
   cord(spine,gold,.008,[[s*.14,1.131,-.066],[s*.083,1.069,-.122],[0,1.022,-.143]])
 }
 bead(spine,color,0,1.147,-.025,.111,.046,.103)
 shape(face,skin,[[1.16,-.07,0,0],[1.171,-.07,.034,.04],[1.208,-.052,.059,.069],[1.243,-.05,.068,.078],[1.282,-.048,.069,.074],[1.329,-.041,.041,.051],[1.344,-.041,0,0]],20)
 shape(face,skin,[[1.203,-.124,.011,.008],[1.213,-.13,.013,.016],[1.244,-.121,.006,.009]])
 cord(face,0x643830,.003,[[-.021,1.192,-.119],[0,1.19,-.121],[.021,1.192,-.119]])
 const hair=/黄盖|华佗/.test(name)?0xbab3a1:black
 if(beard)shape(face,hair,[[name==='关羽'?.956:1.095,-.154,0,0],[1.159,-.092,.042,.042],[1.193,-.072,.058,.046]])
 for(const s of [-1,1]){
   cord(face,black,.004,[[s*.01,1.245,-.131],[s*.036,1.251,-.12],[s*.056,1.252,-.102,.2]])
   bead(face,black,s*.029,1.235,-.121,.012,.0035,.004)
   if(beard)cord(face,hair,.006,[[0,1.201,-.127],[s*.026,1.196,-.122],[s*.048,1.166,-.119,.1]])
   shape(face,lady||scholar?black:steel,[[1.154,-.028,.019,.058,s*.078],[1.242,-.028,.017,.065,s*.069],[1.293,-.041,.014,.054,s*.066]])
 }
 if(scholar||lady){
   bead(face,black,0,1.298,-.036,.084,.052,.096)
   shape(face,scholar?iron:hair,[[1.308,-.028,.058,.063],[1.367,-.011,.072,.067],[1.397,0,.065,.056],[1.405,0,0,0]])
   cord(face,gold,.006,[[-.096,1.338,-.036],[0,1.352,-.081],[.096,1.338,-.036]])
 }else{
   shape(face,steel,[[1.263,-.039,.105,.119],[1.284,-.039,.089,.093],[1.323,-.032,.073,.074],[1.354,-.026,.034,.041],[1.371,-.02,0,0]])
   shape(face,gold,[[1.26,-.039,.107,.121],[1.27,-.039,.105,.117]])
   for(const s of [-1,1]){
     cord(face,light,.009,[[0,1.259,-.161],[s*.057,1.296,-.123],[s*.097,1.355,-.073,.1]])
     const length=name==='吕布'?1.66:1
     for(let j=0;j<7;j++)cord(tuft,silver?0xcac2af:0x881a11,.008,[[0,1.346,-.025],[s*.021,1.392,0],[s*.047,1.437+j*.005,.085],[s*.083,1.421+j*.006,.172*length],[s*.122,1.271+j*.014,.32*length,.1]])
   }
 }
 const geo=new T.BufferGeometry()
 for(const [attr,data,size] of [['position',v,3],['color',rgb,3],['skinWeight',weights,4],['metalFinish',finish,1]])geo.setAttribute(attr,new T.Float32BufferAttribute(data,size))
 geo.setAttribute('skinIndex',new T.Uint16BufferAttribute(joints,4))
 geo.setIndex(indices);geo.computeVertexNormals()
 const mat=new T.MeshStandardMaterial({vertexColors:true,side:T.DoubleSide})
 mat.onBeforeCompile=shader=>{
   shader.vertexShader='attribute float metalFinish; varying float gloss;\n'+shader.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\n gloss=metalFinish;')
   shader.fragmentShader='varying float gloss;\n'+shader.fragmentShader.replace('#include <roughnessmap_fragment>','#include <roughnessmap_fragment>\n roughnessFactor=mix(.83,.34,gloss);').replace('#include <metalnessmap_fragment>','#include <metalnessmap_fragment>\n metalnessFactor=gloss*.48;')
 }
 const m=new T.SkinnedMesh(geo,mat)
 m.add(bones[0]);m.bind(new T.Skeleton(bones))
 m.position.z=-2.55
 m.castShadow=m.receiveShadow=true
 m.poseAt=(time,motion=0,step=0)=>{
   const t=time*.001+seat,breath=Math.sin(t*1.9)
   bones[neck].rotation.x=.038*breath+motion*.1
   bones[head].rotation.x=.06*Math.sin(t*1.9+.6)
   bones[head].rotation.y=.09*Math.sin(t*.9)
   bones[tail].rotation.z=.18*Math.sin(t*2.4)
   bones[spine].rotation.x=.018*breath-motion*.17
   bones[face].rotation.y=.24*Math.sin(t*.74)
   bones[cloth].rotation.x=-.11*Math.sin(t*2)-motion*.46
   bones[tuft].rotation.x=.12*Math.sin(t*2.6)
   bones[seatBone].position.y=.24+.024*motion*Math.abs(Math.sin(step))
   for(const {hip,knee,ankle,rear,s} of legs){
     const a=step+(rear?Math.PI:0)+(s<0?Math.PI:0),lift=motion*Math.max(0,Math.sin(a))
     bones[hip].rotation.x=motion*.44*Math.cos(a)
     bones[knee].rotation.x=lift*(rear?.62:-.94)
     bones[ankle].rotation.x=lift*.47
   }
 }
 m.release=()=>{geo.dispose();mat.dispose();m.skeleton.dispose()}
 return m
}
