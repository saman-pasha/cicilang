"""comb.py MERGE: the lines of the library that a merge commit has and neither parent has, each as its differences from its nearest line of either parent"""
import subprocess,sys,re,difflib
m=sys.argv[1]; g=lambda *a:subprocess.run(['git']+list(a),capture_output=True,text=True).stdout
fs=[f for f in g('diff','--name-only',m+'^1',m,'--','library').split() if f.endswith('.pl')]
tk=lambda s:re.findall(r'\w+|\s+|[^\w\s]',s)
for f in fs:
    A,B,R=[g('show','%s:%s'%(x,f)).split('\n') for x in (m+'^1',m+'^2',m)]; sa,sb=set(A),set(B)
    for i,l in enumerate(R):
        if l in sa or l in sb or not l.strip(): continue
        k=l[:28]; out=[]
        for n,X in (('1',A),('2',B)):
            c=[x for x in X if x[:28]==k] or [x for x in X if x[:14]==l[:14]]
            if not c: out.append(n+': none'); continue
            b=max(c,key=lambda x:difflib.SequenceMatcher(None,x[:900],l[:900],autojunk=False).quick_ratio()); P,Q=tk(b),tk(l); d=[]
            for q,a1,a2,b1,b2 in difflib.SequenceMatcher(None,P,Q,autojunk=False).get_opcodes():
                if q!='equal': d.append('{-'+''.join(P[a1:a2])+'-}{+'+''.join(Q[b1:b2])+'+}')
            out.append(n+': '+' … '.join(d)[:int(sys.argv[2]) if len(sys.argv)>2 else 500])
        print('%s:%d %s\n   %s\n   %s'%(f[12:],i+1,l[:70],out[0],out[1]))
