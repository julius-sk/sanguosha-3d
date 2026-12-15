import {landscape} from './theater.js'
import {muster,roster,face} from './muster.js'
const $=id=>document.getElementById(id)
const roles={lord:'主公',loyalist:'忠臣',rebel:'反贼',renegade:'内奸'}
const suit={spade:'♠',club:'♣',heart:'♥',diamond:'♦'}
const glyph=['','一','二','三','四','五','六','七','八']
const names={slash:'杀',jink:'闪',peach:'桃',analeptic:'酒',duel:'决斗',fire__slash:'火杀',thunder__slash:'雷杀',tj_poison__slash:'毒杀',iron_chain:'铁索连环',savage_assault:'南蛮入侵',archery_attack:'万箭齐发',fire_attack:'火攻',snatch:'顺手牵羊',dismantlement:'过河拆桥',amazing_grace:'五谷丰登',god_salvation:'桃园结义',nullification:'无懈可击',supply_shortage:'兵粮寸断',indulgence:'乐不思蜀',lightning:'闪电',ex_nihilo:'无中生有',collateral:'借刀杀人'}
const hints={杀:'对攻击范围内的目标发动攻击',酒:'增强本回合下一张杀',桃:'回复体力',闪:'响应杀，避开攻击',铁索连环:'选择一至两支部队，改变连环状态',南蛮入侵:'其余各席需打出杀，否则可能受伤',万箭齐发:'其余各席需使用闪，否则可能受伤',决斗:'双方轮流打出杀',过河拆桥:'弃置目标的一张牌',顺手牵羊:'取得目标的一张牌',的卢:'装备后，其他人计算与你的距离时加一',无懈可击:'抵消锦囊效果',火攻:'对有手牌的部队发动火攻',无中生有:'摸两张牌',借刀杀人:'先指定持械者，再选被攻击者'}
let game,card=null,picks=[],discards=[],inspect=0,busy=true,skip=false,history=[],view=[],speed=1
const field=landscape($('valley'),choose)
let audio,review=0
function parade(n){
 review=n
 field.review(n)
 $('valley').classList.toggle('reviewing',!!n)
 $('review').textContent=n?'回战场':'检阅'
 $('parade').hidden=!n
 if(n){
   const p=view[n-1]
   $('paradeName').replaceChildren(face(p,'mini'),document.createTextNode(glyph[n]+'席 · '+p.general+'　'+p.hp+'/'+p.maxHp))
 }
}
$('review').onclick=()=>parade(review?0:[inspect,1,...view.map(p=>p.seat)].find(n=>n&&!view[n-1].dead)||0)
for(const [id,step] of [['prev',-1],['next',1]])$(id).onclick=()=>{
 for(let j=1;j<=8;j++){
   const n=(review-1+step*j+8)%8+1
   if(!view[n-1].dead){parade(n);break}
 }
}
function tone(hz,length,volume=.055){
 if(!audio||audio.state!=='running')return
 const t=audio.currentTime,osc=audio.createOscillator(),gain=audio.createGain()
 osc.type=hz<160?'sine':'triangle'
 osc.frequency.setValueAtTime(hz,t)
 osc.frequency.exponentialRampToValueAtTime(hz<160?hz*.32:hz*.98,t+length)
 gain.gain.setValueAtTime(.001,t);gain.gain.exponentialRampToValueAtTime(volume,t+.009)
 gain.gain.exponentialRampToValueAtTime(.0001,t+length)
 osc.connect(gain).connect(audio.destination);osc.start(t);osc.stop(t+length)
}
$('audio').onclick=async()=>{
 if(!audio)audio=new AudioContext()
 else if(audio.state==='running'){await audio.suspend();$('audio').textContent='音效关';return}
 await audio.resume();tone(125,.45,.11);$('audio').textContent='音效开'
}
const role=i=>i===1?game.role:view[i-1].role
const selected=()=>game.hand.find(c=>c.id===card)
const options=()=>game.actions.filter(a=>a.card===card)
const compatible=(a,list)=>selected()?.name==='铁索连环'?list.every(n=>a.targets.includes(n)):list.every((n,i)=>a.targets[i]===n)
const exact=()=>options().find(a=>a.targets.length===picks.length&&compatible(a,picks))
const eligible=()=>game.kind==='tactic'?game.actions.filter(a=>a.seat&&a.enabled).map(a=>a.seat):view.map(p=>p.seat).filter(n=>!picks.includes(n)&&options().some(a=>compatible(a,[...picks,n])))
const teamA=()=>['lord','loyalist'].includes(game.role)
const humanWin=()=>game.winner.split('+').includes(game.role)
function button(text,fn,cls=''){
 const b=document.createElement('button');b.textContent=text;b.onclick=fn;b.className=cls;return b
}
function showPanel(title){
 $('heading').textContent=title;$('paper').replaceChildren()
 if(!$('panel').open)$('panel').showModal()
 $('paper').parentElement.scrollTop=0
}
function paragraph(value){
 const p=document.createElement('p');p.textContent=value;$('paper').append(p)
}
$('close').onclick=()=>$('panel').close()
$('roster').onclick=()=>{
 showPanel('中军帐 · 一席')
 roster($('paper'),game.current,'当前')
 if(game.backup)roster($('paper'),game.backup,'后备')
 else paragraph('当前没有可用的后备。')
 paragraph('本队剩余接替名额　'+game.quota[teamA()?0:1]+'　·　两队各自共用名额。')
}
$('help').onclick=()=>{
 showPanel('八阵川 · 军规')
 paragraph('你指挥一席，其余七席由电脑控制。主公与三名忠臣同阵营，内奸是三名反贼的主帅。敌方主帅彻底出局即获胜。')
 paragraph('两位主帅开局公开。旗色仅用于认席，未亮明身份的部队可能是友军。每队共用两次替补名额，每席最多接替一次。')
 paragraph('先点手牌，再点青色圈内的目标。金线和序号表示已选顺序，再点一次撤回。无须选目标的牌可直接确认。灰牌可查看说明。')
 paragraph('开局先选首发再选后备。点「检阅」可近看各军，左右切换，按 Esc 返回。点「军帐」可查看本席人选和技能。技能询问出现时可发动、放弃或委托电脑代选一次。金色技能按钮可选手牌或目标，再点发动。按 Esc 可取消。其他技能、转化和复杂询问由电脑处理。')
 paragraph('结束出牌后，若超出上限且有选择余地，点选要弃掉的手牌。遇到可响应的普通手牌，可自行决定是否打出。')
 paragraph('实战使用基础武将池。此版显示公开装备、手牌数和体力。战报节选出牌与状态变化，未逐项展示所有技能、判定和抵消。')
 paragraph('阵列人数按体力比例显示，不改变距离。刷新可回到当前选择。关闭启动窗口会结束本局。')
}
$('log').onclick=()=>{
 showPanel('行军战报 · 第 '+game.seed+' 局')
 paragraph('最新在上　·　仅列公开记录')
 for(const row of history.slice().reverse())paragraph(row)
 if(!history.length)paragraph('两军就位，等待出牌。')
}
function newGame(){
 showPanel('重新布阵')
 paragraph('开启新局会结束当前对战。重打本局可以试试另一种出牌顺序。')
 const seed=game?.seed??1
 for(const [name,next] of [['重打本局',seed],['下一局',seed%999999+1],['随机对局',1+Math.floor(Math.random()*999999)]]){
   $('paper').append(button(name,()=>{$('panel').close();send({type:'start',game:game?.game,seed:next})},name==='下一局'?'primary':''))
 }
}
$('new').onclick=newGame
$('speed').onclick=()=>{speed=speed===1?3:speed===3?0:1;$('speed').textContent=speed===0?'无演出':speed===3?'快进':'常速';if(!speed)$('skip').click()}
$('skip').onclick=()=>{skip=true;field.skip()}
$('sky').onclick=()=>{
 const t=game.terrain
 showPanel(t.name+' · 第 '+t.round+' 轮 · '+(t.rain?'雨':'晴'))
 paragraph('下轮'+(t.nextRain?'降雨，滩地变浅水，林地不再增加火伤。':'晴天，滩地干燥，林地增加火伤。'))
 for(let j=0;j<4;j++){
   const cell=t.map[j]
   paragraph((j+1)+'、'+(j+5)+' 席　'+cell.base+(cell.flooded?' → 浅水':'')+'　'+(cell.bonus==='thunder'?'雷电伤害 +1':cell.bonus==='fire'?'火焰伤害 +1':'无额外伤害'))
 }
 paragraph('铁索传导时按每一席的地形分别计算，地形加伤不会带到下一席。普通伤害、体力流失和八席距离不变。')
}
function describe(e){
 if(e.type==='weather')return e.terrain.name+' · 第 '+e.terrain.round+' 轮 · '+(e.terrain.rain?'降雨，滩地积水':'晴，林地易燃')
 if(e.type==='terrain')return e.seat+' 席 · '+e.land+(e.element==='thunder'?' 雷伤':' 火伤')+' +1'
 const name=e.name||names[e.card]||e.card
 if(e.type==='card')return e.source+' 席 · '+name+(e.targets?.length?' → '+e.targets.join('、')+' 席':'')
 if(e.type==='response')return e.seat+' 席响应 · '+name
 if(e.type==='status')return e.seat+' 席 · '+({active:'重返战场',dead:'阵亡',waiting:'等待援军',eliminated:'出局'}[e.state])
 if(e.type==='replacement')return e.seat+' 席 · 援军接替'
 if(e.type==='health')return e.seat+' 席 · 体力 '+e.hp+' / '+e.maxHp
 return '战局结束'
}
function paint(focus=0){
 const valid=busy?[]:eligible()
 const element=card===null?'':({雷杀:'thunder',闪电:'thunder',火杀:'fire',火攻:'fire'})[selected()?.name]
 field.draw(view,valid,picks,focus||inspect)
 field.units.forEach(({label},i)=>{
   const n=i+1,p=view[i],r=role(n),order=picks.indexOf(n)
   const title=(n===1?'我':glyph[n])+' · '+(p.general||roles[r]||'未明')
   label.className='army'+(n===1?' mine':'')+(p.dead?' gone':'')+(order>=0?' chosen':valid.includes(n)?' ok':focus===n||inspect===n?' focus':'')
   label.innerHTML='<b>'+title+'</b>'+(p.dead?(p.waiting?'待援':'阵亡'):p.hp+'/'+p.maxHp)+'<small>手 '+p.hand+'</small><i><u style="width:'+100*Math.max(0,Math.min(1,p.hp/p.maxHp))+'%"></u></i>'
   if(p.portrait){
     label.prepend(face(p,'medallion'))
     if(r&&n!==1){
       const roleTag=document.createElement('span')
       roleTag.className='office'
       roleTag.textContent=roles[r]
       label.append(roleTag)
     }
   }
   const tile=game.terrain?.map[i]
   if(tile&&!p.dead){
     const mark=document.createElement('span')
     mark.className='land '+tile.bonus+(element&&element===tile.bonus?' bonus':'')
     mark.textContent=tile.name+(tile.bonus==='thunder'?' 雷+1':tile.bonus==='fire'?' 火+1':'')
     label.append(mark)
   }
   label.dataset.mark=order>=0?String(order+1):p.chained?'连':p.judge?.length?'判':''
 })
}
function choose(n){
 if(busy||!game)return
 tone(392,.18)
 if(game.kind==='tactic'){
   const action=game.actions.find(a=>a.seat===n)
   if(action)submit(action.id)
   else $('tip').textContent='此席不可选，请按技能要求选牌或点青圈。'
   return
 }
 if(card!==null&&options().length){
   if(picks.includes(n))picks=picks.slice(0,picks.indexOf(n))
   else if(eligible().includes(n))picks.push(n)
   else if(options().some(a=>compatible(a,[n])))picks=[n]
   else{$('tip').textContent='该席位不可选。青色圈标出可选目标。';return}
   inspect=0
 }else inspect=inspect===n?0:n
 render()
}
function select(id){
 if(review)parade(0)
 if(busy)return
 tone(523,.13)
 if(game.kind==='tactic'){
   const action=game.actions.find(a=>a.toggle===id)
   if(action)submit(action.id)
   return
 }
 if(game.kind==='discard'){
   const a=game.actions.find(a=>a.card===id)
   if(!a)return
   if(discards.includes(a.id))discards=discards.filter(i=>i!==a.id)
   else if(discards.length<game.count)discards.push(a.id)
   render();return
 }
 card=card===id?null:id;picks=[];inspect=0;render()
}
function buildHand(){
 $('hand').replaceChildren()
 for(const c of game.hand){
   const usable=game.actions.some(a=>a.card===c.id||a.toggle===c.id)
   const b=button('',()=>select(c.id),'card'+(usable?'':' inactive')+(c.name.length>3?' long':''))
   b.style.setProperty('--letters',c.name.length)
   b.dataset.id=c.id;b.setAttribute('aria-label',c.name)
   const rank=document.createElement('span'),name=document.createElement('span'),seal=document.createElement('span')
   rank.className='rank'+(['diamond','heart'].includes(c.suit)?' red':'')
   rank.textContent=(suit[c.suit]||'')+({1:'A',11:'J',12:'Q',13:'K'}[c.number]||c.number)
   seal.className='seal';seal.textContent=c.category||(['杀','闪','桃','酒','雷杀','火杀','毒杀'].includes(c.name)?'基本':'军令')
   name.className='name';name.textContent=c.name;b.title=c.description||hints[c.name]||c.name
   b.append(rank,name,seal);$('hand').append(b)
 }
 if(!game.hand.length)$('hand').textContent='暂无手牌'
}
function render(){
 const invoke=game.kind==='invoke',tactic=game.kind==='tactic'
 $('tactics').replaceChildren(...game.actions.filter(a=>a.tactic).map(a=>button(a.tactic,()=>submit(a.id),'primary')))
 $('auto').hidden=tactic
 const c=selected(),end=game.kind==='end',respond=game.kind==='response',discard=game.kind==='discard'
 $('mission').textContent='你是'+roles[game.role]+'　·　'+(teamA()?'护主公，击败内奸':'护内奸，击败主公')
 $('role').textContent=roles[game.role]+'　'+view[0].hp+'/'+view[0].maxHp
 $('gear').textContent='手牌上限 '+game.limit+'　'+(view[0].equip.join(' · ')||'无装备')
 $('reserve').textContent='主忠援军 '+game.quota[0]+'　反内援军 '+game.quota[1]
 $('summary').textContent='一席 · '+roles[game.role]+'　'+$('gear').textContent
 $('dispatch').textContent=history.slice(-2).join('\n')||'八阵川　·　两军就位'
 $('phase').textContent=end?'终局':invoke||tactic?game.skill.name:discard?'弃牌阶段':respond?'请响应':'出牌阶段'
 $('pass').hidden=discard
 $('pass').textContent=tactic?'取消技能':invoke?'不发动':respond?'放弃响应':'结束出牌'
 $('commit').textContent=end?'再战':invoke||tactic?'发动':discard?'弃牌':respond?'响应':'出牌'
 $('commit').disabled=busy||(tactic?!game.actions.some(a=>a.confirm):discard?discards.length!==game.count:!invoke&&!end&&!exact())
 $('auto').disabled=$('pass').disabled=busy||end
 $('new').disabled=busy
 $('detail').hidden=!inspect
 if(inspect){
   const p=view[inspect-1]
   $('detail').textContent=inspect+' 席 · '+(roles[role(inspect)]||'身份未明')+'　手牌 '+p.hand+'　'+(p.equip.join('、')||'无装备')+(p.chained?'　连环':'')+(p.shield?'　护甲 '+p.shield:'')+(p.judge?.length?'　判定 '+p.judge.join('、'):'')
 }
 for(const b of $('hand').querySelectorAll('button')){
   b.disabled=busy||end||invoke;b.classList.toggle('selected',tactic?game.skill.cards.includes(Number(b.dataset.id)):discard?game.actions.some(a=>a.card===Number(b.dataset.id)&&discards.includes(a.id)):Number(b.dataset.id)===card)
 }
 let tip=respond?(game.prompt||'请选择可响应的牌，或放弃响应'):(game.actions.length?'选择手牌，按青色标记指定目标。点旗查看军情。':'暂无可直接使用的手牌，可结束出牌或让电脑尝试技能。')
 if(c){
   const brief=hints[c.name]||c.description?.split('效果：').at(-1)||'按提示选择目标'
   tip=c.name+' · '+(!options().length?'此时不可用　':'')+(respond?game.prompt:brief.length>28?brief.slice(0,27)+'…':brief)+(picks.length?'　已选 '+picks.join(' → ')+' 席':'')
 }
 $('info').hidden=!c&&!invoke&&!tactic
 $('info').textContent=invoke||tactic?'技能':'牌义'
 if(tactic){
   const guide={离间:'弃一张手牌，后选者向先选者决斗',反间:'选一席猜花色并获得你的一张牌',苦肉:'失去一点体力，摸两张牌',制衡:'弃任意张手牌，摸等量牌',仁德:'选手牌交给另一席',青囊:'弃一张手牌，选一席回复体力',结姻:'弃两张手牌，选一名受伤男性'}
   tip=guide[game.skill.name]||game.skill.description
   if(game.skill.cards.length)tip+=' · 已选 '+game.skill.cards.length+' 张'
   if(picks.length)tip+=' · '+picks.join(' → ')+' 席'
 }
 if(invoke)tip=game.prompt||game.skill.description||'是否发动该技能？'
 if(discard)tip='选择要弃置的手牌　'+discards.length+' / '+game.count+'　·　优先保留关键防御牌'
 if(end)tip=game.winner?(humanWin()?'我方获胜':'我方败北'):'本局结束'
 $('tip').textContent=tip
 paint()
}
function setWeather(t){
 game.terrain=t
 field.weather(t)
 $('sky').hidden=!t
 document.querySelector('.place span').textContent=t?t.name:'四对四 · 身份战'
 if(t)$('sky').textContent=t.round+'轮 · '+(t.rain?'雨':'晴')+' › '+(t.nextRain?'雨':'晴')
}
async function playEvents(events){
 const shown=events.filter(e=>e.type!=='end')
 for(const e of shown){
   if(e.type==='weather'){setWeather(e.terrain);continue}
   const p=view[e.seat-1]
   if(e.type==='health')e.delta=e.hp-p.hp
   if(e.type==='health'||e.type==='replacement'){p.hp=e.hp;p.maxHp=e.maxHp}
   if(e.type==='replacement'){p.dead=false;p.waiting=false}
   if(e.type==='status'){p.dead=e.state!=='active';p.waiting=e.state==='waiting'}
   if(skip||!speed||document.hidden)continue
   $('notice').hidden=false;$('notice').textContent=describe(e)
   paint(e.source||e.seat)
   const major=['savage_assault','archery_attack'].includes(e.card)||e.type==='replacement'
   if(major){$('notice').hidden=true;$('phase').textContent=e.name||names[e.card];$('tip').textContent=describe(e)}
   else{$('phase').textContent='行军中';$('tip').textContent='等待战局结算…'}
   if(major||e.type==='health')tone(major?103:135,.42,.12)
   else if(e.type==='response')tone(659,.24)
   const badge=e.type==='terrain'?(e.element==='thunder'?'雷 +1':'火 +1'):e.type==='response'?(e.name||names[e.card]||'响应'):e.delta?(e.delta>0?'+':'')+e.delta:''
   const label=field.units[e.seat-1]?.label
   if(badge&&label){
     label.dataset.result=badge
     label.classList.toggle('loss',e.delta<0)
   }
   const duration=major?1560:Math.max(badge?440:0,Math.min(570,8500/shown.length))
   try{await field.animate(e,duration/speed)}
   finally{if(label){delete label.dataset.result;label.classList.remove('loss')}}
 }
 $('notice').hidden=true
}
async function send(body){
 if(review)parade(0)
 $('review').disabled=true
 busy=true;skip=false;inspect=0;picks=[];discards=[];card=null
 $('info').hidden=true;$('roster').disabled=true
 $('detail').hidden=true;$('new').disabled=true
 for(const b of document.querySelectorAll('#commands button,#tactics button,.card'))b.disabled=true
 $('tip').textContent='等待战局结算…';$('phase').textContent='行军中'
 if(body.type==='start')$('loading').hidden=false
 try{
   const res=await fetch('/turn',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(body)})
   const next=await res.json()
   if(!res.ok)throw Error(next.error)
   if(body.type!=='choose')history=[]
   if(next.kind==='draft'){
     game=next;view=[];busy=false
     setWeather(null)
     $('new').disabled=false
     $('loading').hidden=true
     $('mission').textContent='一席 · '+roles[game.role]
     $('reserve').textContent='';$('role').textContent='待命';$('gear').textContent=''
     $('phase').textContent='整备';$('tip').textContent='等待出征'
     $('hand').replaceChildren()
     $('dispatch').textContent=$('summary').textContent=''
     field.units.forEach(u=>u.label.hidden=true)
     muster(game,roles,submit)
     return
   }
   history.push(...next.events.map(e=>e.seq+'　'+describe(e)))
   if(body.type==='choose'&&view.length&&next.events.length){
     $('skip').hidden=false
     await playEvents(next.events)
   }
   game=next;if(game.kind==='tactic')picks=[...game.skill.targets];view=structuredClone(game.players)
   field.units.forEach(u=>u.label.hidden=false)
   setWeather(game.terrain)
   $('review').disabled=!view.some(p=>!p.dead)
   if(game.current){
     $('portrait').replaceChildren(face(game.current))
     $('commander').textContent=game.current.name
   }
   $('roster').disabled=false
   busy=false;$('skip').hidden=$('loading').hidden=true
   buildHand();render()
   if(game.kind==='end'){
     showPanel(!game.winner?'本局结束':humanWin()?'大捷 · 我方获胜':'惜败 · 我方主帅出局')
     paragraph('第 '+game.seed+' 局　·　'+roles[game.role]+'　·　'+history.length+' 条公开记录')
     paragraph(game.winner?'胜方　'+game.winner.split('+').map(x=>roles[x]||x).join('、'):'未收到胜方信息')
     $('paper').append(button('再战',newGame,'primary'),button('复盘战报',()=>$('log').click()))
   }
 }catch(err){
   $('loading').hidden=$('notice').hidden=$('skip').hidden=true
   $('tip').textContent='连接中断，请刷新窗口。';$('phase').textContent='暂停'
   showPanel('对局暂停');paragraph(err.message);$('paper').append(button('重新连接',()=>location.reload()))
 }
}
function submit(action){
 if(!busy&&game.kind!=='end'){tone(121,.34,.105);send({type:'choose',game:game.game,seq:game.seq,action,terrain:game.kind==='draft'&&$('terrain').value})}
}
$('info').onclick=()=>{const c=game.kind==='invoke'||game.kind==='tactic'?game.skill:selected();if(c){showPanel(c.name);paragraph(c.description||hints[c.name]||'暂无说明')}}
$('commit').onclick=()=>{if(game.kind==='end')newGame();else if(game.kind==='tactic')submit(game.actions.find(a=>a.confirm).id);else if(game.kind==='invoke')submit(1);else if(game.kind==='discard')submit(discards);else if(exact())submit(exact().id)}
$('pass').onclick=()=>submit(0)
$('auto').onclick=()=>submit(-1)
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'&&!busy&&!$('panel').open&&game&&game.kind!=='draft'){if(review){parade(0);return}if(game.kind==='tactic'){submit(0);return}card=null;picks=[];discards=[];inspect=0;render()}
})
document.addEventListener('visibilitychange',()=>{if(document.hidden&&busy)$('skip').click()})
$('log').disabled=true
send({type:'state'}).then(()=>{$('log').disabled=!game})




