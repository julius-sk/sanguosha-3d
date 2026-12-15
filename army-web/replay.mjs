const schema={
 card:['source','targets','card'],response:['seat','card'],health:['seat','hp','maxHp'],
 status:['seat','state'],replacement:['seat','hp','maxHp'],end:[]
}
export const states={active:'在场',dead:'阵亡',waiting:'待援',eliminated:'出局'}
const seat=n=>Number.isInteger(n)&&n>=1&&n<=8
function check(ok,where){if(!ok)throw Error('Invalid replay at '+where)}
function fields(obj,keys,where){
 check(Object.keys(obj).length===keys.length&&keys.every(k=>Object.hasOwn(obj,k)),where)
}
function health(o){return Number.isInteger(o.hp)&&Number.isInteger(o.maxHp)&&o.maxHp>0}
export function timeline(data){
 fields(data,['version','seats','events'],'root')
 check(data.version===1&&data.seats.length===8&&data.events.at(-1)?.type==='end','header')
 const frames=[data.seats.map((s,i)=>{
   fields(s,['seat','hp','maxHp'],'seat')
   check(s.seat===i+1&&health(s),i+1)
   return {...s,state:'active'}
 })]
 data.events.forEach((e,i)=>{
   const n=i+1
   check(e.seq===n&&Object.hasOwn(schema,e.type),n)
   fields(e,['type','seq',...schema[e.type]],n)
   if('seat' in e)check(seat(e.seat),n)
   if('card' in e)check(typeof e.card==='string'&&e.card.length>0,n)
   if(e.type==='card')check(seat(e.source)&&Array.isArray(e.targets)&&e.targets.every(seat),n)
   if(e.type==='end')check(n===data.events.length,n)
   const next=frames[i].slice()
   const j=e.seat-1
   if(e.type==='status'){
     check(Object.hasOwn(states,e.state),n)
     check(next[j].state!=='eliminated',n)
     if(e.state==='waiting')check(next[j].state==='dead',n)
     next[j]={...next[j],state:e.state}
   }
   if('hp' in e){
     check(health(e),n)
     next[j]={...next[j],hp:e.hp,maxHp:e.maxHp,state:e.type==='replacement'?'active':next[j].state}
   }
   frames.push(next)
 })
 return frames
}
