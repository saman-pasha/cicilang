# st.py ID STATE WHY: keeps status.json
import json, sys, os
p=os.path.dirname(os.path.abspath(__file__))+'/status.json'
d=json.load(open(p)) if os.path.exists(p) else {}
a=sys.argv[1:]
while a: i,s,w=a[:3]; a=a[3:]; d[i]={"s":s,"why":w}
json.dump(d,open(p,'w'),indent=1); print(len(d))
