import {roundel} from './infantry-motion.js'
import * as T from 'three'
const pi=Math.PI
const oval=new T.SphereGeometry(.5,10,7),cap=new T.SphereGeometry(.5,10,5,0,pi*2,0,pi/2)
const coat=new T.CylinderGeometry(.36,.5,1,9),plate=new T.CylinderGeometry(.5,.5,1,10)

const leather=0x442821,steel=0x36404b,edge=0xb18346,gold=0xf7c76a,skin=0xc98d62,ink=0x191922
export function regiment({add,box,cone,disc,shade,mark,rand},color,detail){
 const rowCount=8
 for(let j=0;j<rowCount*10;j++){
   const x=(j%10-4.5)*.484+(rand()-.5)*.036,z=(Math.floor(j/10)-3.5)*.51+(rand()-.5)*.035
   const h=.965+.08*rand()
   function part(g,c,a,b,d,w,y,l,rx=0,ry=0,rz=0){const head=b>=.53&&a<.16&&g!==cone;const f=head?.73:.86;add(g,c,x+a*f,(head?.56+(b-.53)*.76:b)*h,z+d*f,w*f,y*h*(head?.76:1),l*f,rx,ry,rz)}
   const veteran=j%10===0||j%10===9
   if(!detail){
     shade(x+.045,z+.035,.41,.31,.007)
     for(const s of [-1,1]){
       part(coat,ink,s*.069,.12,s*.026,.08,.23,.094)
       part(oval,leather,s*.069,.038,s*.026-.018,.09,.071,.141)
       part(oval,steel,s*.133,.45,0,.119,.14,.22)
       part(coat,color,s*.15,.361,-.04,.072,.142,.082,.45)
       part(oval,skin,s*.147,.355,-.121,.06,.072,.075)
     }
     part(coat,color,0,.233,0,.301,.15,.234)
     part(coat,steel,0,.31,0,.294,.157,.216)
     part(coat,0x242b34,0,.436,0,.28,.165,.2)
     part(plate,edge,0,.357,0,.24,.03,.177)
     part(oval,skin,0,.581,-.009,.155,.184,.161)
     part(plate,ink,0,.598,.02,.198,.139,.147)
     part(cap,veteran?edge:steel,0,.63,0,.213,.207,.221)
     part(plate,edge,0,.631,0,.231,.016,.234)
     part(cone,veteran?0xb3251a:color,0,.727,.018,.055,.112,.068,.36)
     part(box,leather,.177,.577,-.151,.018,1.14,.018,-.115)
     part(cone,0xcbd1ce,.177,1.21,-.225,.044,.158,.055,-.115)
     part(cone,0x942e22,.177,1.065,-.206,.05,.133,.061,-.115)
     if(j<20){
       part(plate,edge,-.115,.319,-.182,.345,.054,.435,pi/2)
       part(roundel,0xffffff,-.115,.319,-.216,.325,.374,1,0,pi)
       part(oval,gold,-.115,.319,-.225,.096,.054,.096)
     }
   }else{
     for(const s of [-1,1]){
       part(box,ink,s*.035,.592,-.086,.039,.009,.01,0,0,-s*.16)
       part(box,steel,s*.079,.565,-.035,.025,.095,.069,-.22)
       part(box,edge,s*.131,.449,-.08,.092,.013,.059,0,0,-s*.28)
       part(box,leather,s*.064,.45,-.09,.02,.141,.014,0,0,s*.39)
     }
     part(oval,skin,0,.569,-.087,.023,.039,.025)
     part(oval,j%3?ink:leather,0,.538,-.073,.074,.018,.029)
     part(box,gold,0,.633,-.112,.039,.04,.012,0,0,.785)
     part(plate,color,0,.523,0,.19,.042,.179)
     for(const s of [-1,1]){
       for(let k=0;k<3;k++){
         part(coat,k===1?edge:steel,s*(.121+k*.014),.488-k*.021,0,.11,.038,.195,0,0,-s*.22)
       }
       part(oval,ink,s*.033,.58,-.09,.025,.012,.009)
       part(plate,edge,s*.069,.144,s*.026,.086,.014,.095)
     }
     for(let k=0;k<3;k++){
       part(plate,k===2?edge:0x64717a,0,.396+.037*k,0,.273-.015*k,.008,.194-.01*k)
       part(plate,0x626469,0,.251+.03*k,0,.29-.016*k,.009,.21-.012*k)
     }
     if(j<20){
       part(plate,gold,-.115,.319,-.223,.098,.015,.114,pi/2)
       part(oval,steel,-.115,.319,-.24,.102,.102,.05)
       for(let k=0;k<8;k++)part(oval,gold,-.115+.124*Math.cos(k*pi/4),.319+.16*Math.sin(k*pi/4),-.226,.018,.018,.012)
     }
   }
   mark()
 }
}


