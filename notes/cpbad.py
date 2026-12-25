# cpbad.py TREE JSON: copies whose OLD does not stand once in the tree, and whose fixtures have no line or no file
import json,sys,os,re
from collections import Counter
sys.path.insert(0,os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
T=os.path.abspath(sys.argv[1]); C=json.load(open(sys.argv[2])); txt={}; bad=[]; nof=[]
import lists
L=lists.lines(T); by=set((i[0],os.path.basename(i[2][2])) for i in L if i[2]); pth=[i[2][2] for i in L if i[2]]
for c in C:
    p=T+'/'+c[2]
    if c[2] not in txt: txt[c[2]]=open(p,encoding='utf-8').read() if os.path.isfile(p) else ''
    n=txt[c[2]].count(c[3])
    if n!=1: bad.append((c[0],c[1],n,c[2]))
    miss=[x for x in c[5] if ((c[0],os.path.basename(x)) not in by if '/' not in x else not any(y.endswith('/'+x) for y in pth))]
    if len(miss)==len(c[5]): nof.append((c[0],c[1],c[5][:4]))
print('bad',len(bad),Counter(b[0] for b in bad)); print('nofixture',len(nof),Counter(b[0] for b in nof))
json.dump({'bad':bad,'nof':nof},open('cpbad.json','w'))
