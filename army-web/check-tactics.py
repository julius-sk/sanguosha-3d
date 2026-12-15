import json,subprocess
def probe(seed,name,skill):
 p=subprocess.Popen(['python','-u','-B','../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py','bridge/live.lua',str(seed)],stdin=subprocess.PIPE,stdout=subprocess.PIPE)
 try:
  confirmed=False
  for raw in p.stdout:
   if not raw.startswith(b'@@'):
    if b'[C]' in raw or b'ERROR' in raw:print(raw.decode('utf8','replace')[:200],flush=True)
    continue
   f=json.loads(raw[2:])
   if f['kind']=='draft':
    idx=next(i+1 for i,v in enumerate(f['offers']) if v['name']==name)
    choice=next(a['id'] for a in f['actions'] if a['first']==idx)
   elif confirmed:
    assert f['kind']=='play'
    assert len(f['hand'])==count+{'反间':-1,'离间':-1,'制衡':0,'苦肉':2}[skill]
    if skill=='苦肉':
     assert f['players'][0]['hp']==hp-1
    else:
     assert not any(a.get('tactic')==skill for a in f['actions'])
    if skill=='离间':
     duel=f['events'][0]
     assert duel['card']=='duel' and duel['source']==targets[1] and duel['targets']==targets[:1]
    if skill in ('制衡','离间'):
     assert cards[0] not in [c['id'] for c in f['hand']]
    print(name,skill,'PASS',flush=True)
    return
   elif f['kind']=='invoke':choice=1
   elif f['kind']=='play':
    count,hp=len(f['hand']),f['players'][0]['hp']
    choice=next(a['id'] for a in f['actions'] if a.get('tactic')==skill)
   elif f['kind']=='tactic':
    actions=f['actions']
    cards,targets=f['skill']['cards'],f['skill']['targets']
    confirm=next((a['id'] for a in actions if a.get('confirm')),None)
    if confirm:choice=confirm;confirmed=True
    else:choice=next(a['id'] for a in actions if a.get('enabled'))
   else:choice=-1
   if f['seq']>12:break
   p.stdin.write((str(choice)+'\n').encode());p.stdin.flush()
  raise RuntimeError(name)
 finally:
  p.kill();p.wait()
for args in [(1,'周瑜','反间'),(1,'貂蝉','离间'),(5,'孙权','制衡'),(8,'黄盖','苦肉')]:
 probe(*args)
