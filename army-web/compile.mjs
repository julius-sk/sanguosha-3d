import {readFileSync,writeFileSync} from 'node:fs'
import assert from 'node:assert/strict'
import {timeline} from './replay.mjs'
const rows=readFileSync('trace.txt','utf8').trim().split(/\r?\n/).map(line=>line.split(' '))
const seats=rows.slice(0,8).map(([kind,s,h,m])=>{
 assert.equal(kind,'initial')
 return {seat:+s,hp:+h,maxHp:+m}
})
const events=[]
const add=e=>events.push({seq:events.length+1,...e})
const pending=new Set()
for(const [type,s,a,b,...rest] of rows.slice(8,-8)){
 const seat=+s
 switch(type){
 case 'card':add({type,source:seat,card:a,targets:b?[b,...rest].map(Number):[]});break
 case 'response':add({type,seat,card:a});break
 case 'replacement':
   assert.ok(+a>0&&+a===+b,'Expected full health on replacement')
   add({type,seat,hp:+a,maxHp:+b});break
 case 'health':add({type,seat,hp:+a,maxHp:+b});break
 case 'waiting':pending.add(seat);break
 case 'dead':case 'eliminated':
   add({type:'status',seat,state:type})
   if(type==='dead'&&pending.delete(seat))add({type:'status',seat,state:'waiting'})
   break
 default:throw Error(type)
 }
}
assert.equal(pending.size,0)
add({type:'end'})
const data={version:1,seats,events}
const frames=timeline(data)
for(const [kind,s,h,m] of rows.slice(-8)){
 const u=frames.at(-1)[+s-1]
 assert.deepEqual([u.hp,u.maxHp,u.state==='active'],[+h,+m,kind==='alive'])
}
for(const [index,e] of events.entries()){
 if(['card','response','end'].includes(e.type))assert.deepEqual(frames[index],frames[index+1])
}
for(const invalid of [{seq:0},{privateHand:[1]},{source:9},{targets:[0]}]){
 const copy=structuredClone(data)
 Object.assign(copy.events[0],invalid)
 assert.throws(()=>timeline(copy))
}
console.log(events.length,frames.at(-1))
writeFileSync('match.json',JSON.stringify(data,null,2)+'\n')
