# gencopies.py [OUT]: tools/copies.json from every out/AREA/copies.py: [area, id, file, old, new, [fixtures], what]
import json,glob,os,sys
S='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad'; M=S+'/m'; J=S+'/help/base/tools/copies.json'
old=json.load(open(J)); from collections import Counter
print('old',Counter(o[0] for o in old)); new=[]
for p in sorted(glob.glob(M+'/out/*/copies.py')):
    a=os.path.basename(os.path.dirname(p)); ns={}
    try: exec(compile(open(p,encoding='utf-8').read(),p,'exec'),ns)
    except Exception as e: print('BAD',p,e); continue
    for c in ns.get('COPIES',[]):
        c=list(c); f=c[4] if isinstance(c[4],(list,tuple)) else [c[4]]
        new.append([a,c[0],c[1],c[2],c[3],list(f),c[5] if len(c)>5 else ''])
print('new',len(new),Counter(o[0] for o in new)); ids=Counter(o[1] for o in new); print('twice',[i for i,n in ids.items() if n>1][:10])
o={x[1]:x for x in old}; print('changed',sum(1 for x in new if x[1] in o and o[x[1]][2:5]!=x[2:5]),'added',sum(1 for x in new if x[1] not in o),'gone',len(set(o)-set(ids)))
print('sample',new[0][5],old[0][5])
if len(sys.argv)>1: json.dump(new,open(sys.argv[1],'w'))
