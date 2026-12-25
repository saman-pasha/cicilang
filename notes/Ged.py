"""helpers for the merge's edits: r(file, old, new), conf(file, k, text|'ours'|'theirs')"""
import re
D='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Gt/'
def rd(p): return open(D+p,encoding='utf-8').read()
def wr(p,t): open(D+p,'w',encoding='utf-8').write(t)
def r(p,a,b,n=1):
    t=rd(p); c=t.count(a)
    if c!=n: raise SystemExit('%s: %d times (wanted %d): %s'%(p,c,n,a[:120]))
    wr(p,t.replace(a,b))
C=re.compile(r'<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',re.S)
def conf(p,k,x):
    t=rd(p); i=[0]
    def f(m):
        i[0]+=1
        if i[0]!=k: return m.group(0)
        return {'ours':m.group(1),'theirs':m.group(2),'both':m.group(1)+m.group(2),'swap':m.group(2)+m.group(1)}.get(x,x)
    t2=C.sub(f,t); assert i[0]>=k,(p,k,i[0]); wr(p,t2)
def line(p,start):
    L=[l for l in rd(p).split('\n') if l.startswith(start)]
    if len(L)!=1: raise SystemExit('%s: %d lines start with %s'%(p,len(L),start[:100]))
    return L[0]
