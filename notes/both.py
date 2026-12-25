"""both.py FILE [K:ours|theirs|both|swap ...]: the K-th conflict of FILE (from 1) resolved so; both: ours then theirs"""
import re,sys
p=sys.argv[1]; w=dict((int(x.split(':')[0]),x.split(':')[1]) for x in sys.argv[2:]); t=open(p,encoding='utf-8').read(); k=[0]
def f(m):
    k[0]+=1; h=w.get(k[0],w.get(0))
    if h is None: return m.group(0)
    o,th=m.group(1),m.group(2); return {'ours':o,'theirs':th,'both':o+th,'swap':th+o}[h]
t=re.sub(r'<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',f,t,flags=re.S); open(p,'w',encoding='utf-8').write(t); print(p,k[0],'conflicts,',t.count('<<<<<<< '),'left')
