const {chromium}=require('playwright-core'),assert=require('node:assert/strict')
const {spawn}=require('node:child_process'),{once}=require('node:events')
;(async()=>{
const srv=spawn(process.execPath,['serve.mjs'],{stdio:['ignore','pipe','inherit']})
let browser
try{
 const url=String((await once(srv.stdout,'data'))[0]).trim()
 browser=await chromium.launch({channel:'msedge',args:['--enable-unsafe-swiftshader']})
 const page=await browser.newPage({viewport:{width:1280,height:800}})
 const errors=[]
 page.on('pageerror',e=>{console.error(e.message);errors.push(e.message)})
 page.on('console',m=>{if(m.type()==='error')console.error(m.text())})
 await page.goto(url)
 const click=sel=>page.locator(sel).first().click({timeout:14000})
 const go=async sel=>{
   const wait=page.waitForResponse(res=>res.url().endsWith('/turn'),{timeout:95000})
   await click(sel)
   const f=await (await wait).json()
   assert(!f.error)
   await page.waitForFunction(()=>!document.querySelector('#new').disabled)
   await page.waitForFunction(()=>!document.querySelector('#draft').open||document.querySelector('#march').disabled)
   return f
 }
 await page.waitForSelector('#draft[open],#panel[open]',{timeout:95000})
 assert(await page.isVisible('#draft'),await page.textContent('#paper'))
 if(process.argv.includes('--terrain')){
   await page.selectOption('#terrain','lake')
   let f=await go('#quick')
   assert(f.terrain.rain)
   assert.equal(f.terrain.map[0].bonus,'thunder')
   assert.equal(f.terrain.map[2].bonus,'')
   assert(!await page.isVisible('#panel'),await page.textContent('#paper'))
   assert.equal(await page.locator('.land').count(),8)
   await page.screenshot({path:'lake-preview.png'})
   await click('#sky')
   assert.match(await page.textContent('#paper'),/桥面/)
   await click('#close');await click('#new');await go('#paper button:first-of-type')
   await page.selectOption('#terrain','ford')
   f=await go('#quick')
   assert.equal(f.terrain.map[1].bonus,'fire')
   assert.equal(f.terrain.map[2].bonus,'thunder')
   await page.screenshot({path:'ford-preview.png'})
   await click('#speed');await click('#speed')
   for(let i=0;i<30&&f.terrain.round<2;i++)f=await go('#auto')
   assert(f.terrain.rain&&f.terrain.map[0].flooded)
   assert.equal(f.terrain.map[1].bonus,'')
   assert.deepEqual(errors,[])
   // Visual fixtures only. These do not change a live game or submit choices.
   for(const id of ['ford','lake']){
     const ford=id==='ford'
     const base=ford?['高地','滩地','浅水','滩地','高地','林地','桥面','高地']:['滩地','高地','桥面','林地','高地','滩地','浅水','高地']
     const terrain={id,name:ford?'双渡口':'镜湖关',round:1,rain:true,nextRain:true,map:base.map((g,i)=>{
       const shore=(ford?[3,7]:[0,4]).includes(i)?'river':(ford?[1,5]:[1,3,5,7]).includes(i)?'dike':'dry'
       const name=g==='滩地'&&shore==='river'?'浅水':g
       return {base:g,shore,name,bonus:name==='浅水'?'thunder':''}
     })}
     await page.route('**/turn',r=>r.fulfill({json:{...f,terrain,events:[]}}),{times:1})
     await page.reload()
     await page.waitForSelector('#unit1 .land')
     await page.waitForTimeout(900)
     await page.screenshot({path:id+'-concept.png'})
   }
   assert.deepEqual(errors,[])
   console.log('BOTH MAPS PASS')
   return
 }
 await click('.officer[data-id="1"]')
 await click('.officer[data-id="2"]')
 await click('#swap')
 await page.screenshot({path:'muster-preview.png'})
 assert.match(await page.textContent('#order'),/首发.*周瑜.*后备.*吕布/)
 const invoke=await go('#march')
 assert.equal(invoke.kind,'invoke')
 assert.equal(invoke.skill.name,'英姿')
 await click('#roster')
 assert.match(await page.textContent('#paper'),/周瑜.*吕布/s)
 await click('#close')
 const after=await go('#commit')
 assert.equal(after.hand.length,invoke.hand.length+3)
 await page.waitForFunction(()=>[...document.querySelectorAll('.medallion,#portrait img,.officer img')].every(i=>i.complete&&i.naturalWidth>0))
 assert.equal(await page.locator('.medallion').count(),8)
 await page.screenshot({path:'command-preview.png'})
 await click('#review')
 await page.waitForTimeout(850)
 await page.screenshot({path:'review-preview.png'})
 await click('#next')
 assert.match(await page.textContent('#paradeName'),/二席/)
 await page.keyboard.press('Escape')
 assert(!await page.isVisible('#parade'))
 if(process.argv.includes('--portraits')){assert.deepEqual(errors,[]);return}
 assert.equal((await go('#tactics button')).kind,'tactic')
 assert(await page.isDisabled('#commit'))
 assert.deepEqual((await go('#unit7')).skill.targets,[7])
 assert.deepEqual((await go('#pass')).hand,after.hand)
 await go('#tactics button')
 await go('#unit7')
 await page.screenshot({path:'tactic-preview.png'})
 const result=await go('#commit')
 assert.equal(result.hand.length,after.hand.length-1)
 assert(!result.actions.some(a=>a.tactic==='反间'))
 await click('#new')
 await go('#paper button:first-of-type')
 await go('#quick')
 await page.waitForSelector('#hand .card',{timeout:30000})
 await page.screenshot({path:'war-preview.png'})
 await click('#audio')
 await click('#audio')
 assert.equal(await page.locator('.army').count(),8)
 await click('[aria-label="杀"]')
 assert.equal(await page.locator('.army.ok').count(),2)
 await click('#unit2')
 assert(await page.isEnabled('#commit'))
 await click('#unit2')
 assert(await page.isDisabled('#commit'))
 await click('[aria-label="铁索连环"]')
 await click('#unit7');await click('#unit3')
 await page.screenshot({path:'war-select.png'})
 let frame=await go('#commit')
 assert.equal(frame.events[0].card,'iron_chain')
 assert.deepEqual(frame.events[0].targets.slice().sort(),[3,7])
 await click('[aria-label="的卢"]')
 frame=await go('#commit')
 assert(frame.players[0].equip.includes('的卢'))
 await click('#speed');await click('#speed')
 await click('#log');await click('#close')
 await click('#help');await click('#close')
 for(const [width,height] of [[1366,768],[1024,668],[844,390],[390,844]]){
   await page.setViewportSize({width,height})
   await page.waitForTimeout(350)
   const clipped=await page.evaluate(()=>{
     const battlefield=document.querySelector('main').getBoundingClientRect()
     const boxes=[...document.querySelectorAll('.army')].map(a=>a.getBoundingClientRect())
     return boxes.flatMap((a,i)=>a.y<battlefield.y||a.bottom>battlefield.bottom||a.x<0||a.right>innerWidth||boxes.slice(i+1).some(b=>a.left<b.right&&a.right>b.left&&a.top<b.bottom&&a.bottom>b.top)?[i+1]:[])
   })
   console.log('clipping',width,clipped)
   assert.deepEqual(clipped,[])
   if(width<900)await page.screenshot({path:'size'+width+'.png'})
 }
 await page.setViewportSize({width:1280,height:800})
 let responses=0
 for(let n=0;n<110&&frame.kind!=='end';n++){
   if(frame.kind==='response'){
     console.log('response',frame.prompt)
     responses++
   }
   if(frame.kind==='invoke'){
     frame=await go('#auto')
   }else if(frame.kind==='discard'){
     for(const a of frame.actions.slice(0,frame.count))await click('[data-id="'+a.card+'"]')
     frame=await go('#commit')
   }else if(frame.actions[0]?.card!=null){
     const a=frame.actions[0]
     await click('[data-id="'+a.card+'"]')
     for(const seat of a.targets)await click('#unit'+seat)
     frame=await go('#commit')
   }else frame=await go('#pass')
 }
 assert(frame.winner)
 console.log('end',frame.winner,frame.seq,responses)
 assert(await page.isVisible('dialog'))
 await click('#close');await click('#new')
 frame=await go('#paper button.primary')
 assert.equal(frame.seed,2)
 frame=await go('#quick')
 while(frame.kind==='invoke')frame=await go('#auto')
 frame=await go('#pass')
 assert.equal(frame.kind,'discard')
 assert.equal(frame.count,frame.hand.length-frame.limit)
 assert(frame.count>0)
 for(const a of frame.actions.slice(0,frame.count))await click('[data-id="'+a.card+'"]')
 const discardSeq=frame.seq
 frame=await go('#commit')
 assert.equal(frame.seq,discardSeq+1)
 frame=await go('#auto')
 assert.equal(frame.seq,discardSeq+2)
 await page.reload()
 await page.waitForSelector('#unit1 b')
 await click('#log')
 assert(await page.locator('#paper p').count()>2)
 assert.deepEqual(errors,[])
 console.log('UI PASS')
}finally{if(browser)await browser.close();srv.kill()}
})()






