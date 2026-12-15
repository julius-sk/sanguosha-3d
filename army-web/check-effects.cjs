const {chromium}=require('playwright-core'),assert=require('node:assert/strict')
;(async()=>{
 const browser=await chromium.launch({channel:'msedge',args:['--enable-unsafe-swiftshader']})
 try{
   const p=await browser.newPage({viewport:{width:1280,height:800}})
   const errors=[]
   p.on('pageerror',e=>errors.push(e.message))
   const frame={kind:'play',role:'rebel',hand:[],quota:[2,2],players:Array.from({length:8},(_,i)=>({seat:i+1,hand:4,hp:4,maxHp:4,equip:[]})),actions:[],events:[],limit:4}
   const turns=[[],[{type:'card',card:'archery_attack',source:1,targets:[]}],[{type:'card',card:'savage_assault',source:4,targets:[1,2,3,5,6,7,8]}],[{type:'response',card:'jink',seat:7},{type:'health',seat:2,hp:3,maxHp:4}]]
   await p.route('http://battle.test/**',route=>{
     const name=route.request().url().split('/').pop()
     if(name==='turn')return route.fulfill({json:{...frame,events:turns.shift()}})
     return route.fulfill({path:name||'war.html',contentType:name==='war.js'?'text/javascript':name?'text/css':'text/html'})
   })
   await p.goto('http://battle.test/')
   await p.waitForSelector('#unit1 b')
   await p.evaluate(()=>{
     const raf=window.requestAnimationFrame.bind(window)
     window.requestAnimationFrame=fn=>raf(now=>fn(window.slow?slow+(now-slow)*.25:now))
   })
   for(const card of ['archery','savage']){
     await p.evaluate(()=>window.slow=performance.now())
     await p.click('#pass')
     await p.waitForFunction(()=>['南蛮入侵','万箭齐发'].includes(document.querySelector('#phase').textContent))
     await p.waitForTimeout(card==='archery'?3650:3300)
     await p.screenshot({path:card+'-preview.png'})
     await p.click('#skip')
     await p.evaluate(()=>window.slow=0)
     await p.waitForSelector('#pass:enabled')
     assert(!await p.isVisible('#notice'))
   }
   await p.evaluate(()=>window.slow=performance.now())
   await p.click('#pass')
   await p.waitForSelector('#unit7[data-result="闪"]')
   await p.waitForSelector('#unit2.loss[data-result="-1"]')
   await p.click('#skip')
   await p.waitForSelector('#pass:enabled')
   assert.equal(await p.locator('[data-result]').count(),0)
   assert.deepEqual(errors,[])
   console.log('Effects PASS')
 }finally{await browser.close()}
})()

