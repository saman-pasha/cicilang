import json,sys
p='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/out/A/status.json'
try: d=json.load(open(p))
except Exception: d={}
for a in sys.argv[1:]:
    i,s,w=a.split('|',2); d[i]={'s':s,'why':w}
json.dump(d,open(p,'w'),indent=1); print(len(d),'items; done',[k for k in d if d[k]['s']=='done'])
