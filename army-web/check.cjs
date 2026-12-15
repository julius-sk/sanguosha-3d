const {chromium}=require('playwright-core'),assert=require('node:assert')
;(async()=>{
const browser=await chromium.launch({channel:'msedge',args:['--enable-unsafe-swiftshader']})
try{
const page=await browser.newPage({viewport:{width:1100,height:670}})
page.on('pageerror',e=>console.error(e))
await page.goto(require('url').pathToFileURL(process.cwd()+'/index.html').href)
await page.waitForSelector('span i',{timeout:5000})
await page.screenshot({path:'preview.png'})
for(const sample of [require('./match.json'),require('./bridge/sample.json')]){
const errors=[]
page.on('pageerror',e=>errors.push(e.message))
const slider=page.locator('#position')
await page.click('[data-step="1"]')
assert.equal(await slider.inputValue(),'1')
await page.click('[data-step="-1"]')
assert.equal(await slider.inputValue(),'0')
await page.selectOption('#speed','8')
await page.click('#toggle')
await page.waitForFunction(()=>Number(document.querySelector('#position').value)>2)
await page.click('#toggle')
const stop=await slider.inputValue()
await page.waitForTimeout(400)
assert.equal(await slider.inputValue(),stop)
await page.click('#toggle')
await page.waitForFunction(()=>document.querySelector('#toggle').textContent==='重播',null,{timeout:55000})
const final=await page.locator('span').allTextContents()
const {timeline,states}=await import('./replay.mjs')
const frames=timeline(sample)
const labels=n=>frames[n].map(u=>u.seat+'席　'+(u.state==='active'?'':states[u.state]+' ')+u.hp+'/'+u.maxHp)
assert.deepEqual(final,labels(sample.events.length))
const jump=async n=>slider.evaluate((el,n)=>{el.value=n;el.dispatchEvent(new Event('input'))},n)
for(const n of [0,...sample.events.filter(e=>['status','replacement'].includes(e.type)).map(e=>e.seq),sample.events.length]){
 await jump(n)
 assert.deepEqual(await page.locator('span').allTextContents(),labels(n))
}
assert.deepEqual(errors,[])
console.log('Replay OK',final)
if(sample===require('./match.json'))await page.click('#other')
}
await page.click('#mode')
for(const id of ['rain','rush']){
await page.click('#'+id)
await page.waitForFunction(()=>document.querySelector('p').innerText.includes('演示结束'))
console.log(await page.locator('span').allTextContents())
assert(await page.locator('span').filter({hasText:'3/4'}).count()>0)
await page.click('#reset')
assert.equal(await page.locator('span').filter({hasText:'4/4'}).count(),8)
}
}finally{await browser.close()}
})()


