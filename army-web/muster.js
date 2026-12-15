const $=id=>document.getElementById(id)
function node(tag,cls,text){
 const el=document.createElement(tag)
 el.className=cls
 if(text)el.textContent=text
 return el
}
export function face(g,cls='portrait'){
 const img=node('img',cls)
 img.src='/faces/'+(g.portrait||'anjiang')+'.jpg'
 img.alt=g.name||g.general||''
 img.draggable=false
 return img
}
function describeSkills(host,g){
 for(const s of g.skills||[]){
   const p=node('p','trait')
   p.append(node('b','',s.name),document.createTextNode(s.description||'详情由战场询问给出'))
   host.append(p)
 }
}
export function roster(host,g,caption){
 if(!g)return
 host.append(face(g,'mini'),node('h3','',caption+'　'+g.name+' · '+g.kingdom+'　体力上限 '+g.maxHp))
 describeSkills(host,g)
}
export function muster(game,roles,send){
 const dlg=$('draft'),cards=$('banners'),order=$('order'),confirm=$('march')
 const map=$('terrain'),last=map.value
 map.replaceChildren(new Option('经典 · 无地形',''),...(game.maps||[]).map(t=>new Option(t.name,t.id)))
 if(last)map.value=last
 map.onchange=()=>{
   const t=game.maps?.find(t=>t.id===map.value)
   $('forecast').textContent=t?'　'+(t.rain?'雨':'晴')+' → '+(t.nextRain?'雨':'晴')+'　你在'+t.map[0].base+'　浅水雷伤 +1，晴日林地火伤 +1':''
 }
 map.onchange()
 let pair=[],chosen=null,locked=false
 $('identity').textContent='一席 · '+roles[game.role]
 $('leaders').textContent=game.leaders.map(l=>roles[l.role]+'　'+l.seat+' 席'+(l.name?' · '+l.name:'')).join('　　　 ')
 $('principle').textContent=game.offers.some(g=>g.lord)?'主公将至多一名，体力上限已计入主帅加成。':'两位主帅已就位，你的后备仅自己可见。'
 cards.replaceChildren()
 function matches(a,ids){return (!ids[0]||a.first===ids[0])&&(!ids[1]||a.backup===ids[1])}
 function draw(){
   chosen=pair.length===2?game.actions.find(a=>matches(a,pair)):null
   confirm.disabled=!chosen
   $('swap').disabled=!chosen
   $('undo').disabled=!pair.length
   order.textContent='首发　'+(game.offers[pair[0]-1]?.name||'待选')+'　　　后备　'+(game.offers[pair[1]-1]?.name||'待选')
   cards.querySelectorAll('.officer').forEach((el,i)=>{
     const n=i+1,k=pair.indexOf(n)
     el.setAttribute('aria-pressed',String(k>=0))
     el.dataset.choice=k===0?'首发':k===1?'后备':''
     const valid=k>=0||game.actions.some(a=>matches(a,[pair[0],n]))
     el.disabled=!valid
     el.querySelector('.tag').textContent=k===0?'首发':k===1?'后备':!valid?'不可同选':pair.length?'选为后备':'选为首发'
   })
 }
 game.offers.forEach((g,i)=>{
   const b=node('button','officer')
   b.dataset.kingdom=g.kingdom
   b.dataset.id=i+1
   const top=node('div','crest')
   top.append(node('strong','',g.kingdom),node('small','',(g.lord?'主公将 · ':'')+'体力 '+g.maxHp))
   b.append(face(g),top,node('span','general-name',g.name))
   describeSkills(b,g)
   b.append(node('div','tag'))
   b.onclick=()=>{
     const id=i+1
     if(pair.includes(id))pair=pair.filter(x=>x!==id)
     else pair=pair.length?[pair[0],id]:[id]
     draw()
   }
   cards.append(b)
 })
 $('swap').onclick=()=>{pair.reverse();draw()}
 $('undo').onclick=()=>{pair=[];draw()}
 function deploy(id){
   if(locked)return
   locked=true
   dlg.close()
   send(id)
 }
 $('quick').onclick=()=>deploy(-1)
 confirm.onclick=()=>{if(chosen)deploy(chosen.id)}
 dlg.oncancel=e=>e.preventDefault()
 draw()
 dlg.showModal()
 dlg.scrollTop=0
}
