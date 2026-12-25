"""gather.py TREE: brings each split predicate's later clauses, with the comments directly above them, after the last of its first ones"""
import sys,re,os,subprocess
T=sys.argv[1]; src=open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/split.py').read()
a=src.index('src=open'); b=src.index('seen={}'); sys.argv=['x',T]; ns={'sys':sys,'re':re}; exec(src[a:b],ns); strip,terms=ns['strip'],ns['terms']
def key(s):
    m=re.match(r'([a-z]\w*)(\(?)',s)
    if not m: return None
    n=m.group(1); i=m.end(); k=0
    if m.group(2):
        d=1;k=1
        while i<len(s) and d:
            c=s[i]
            if c in '([{': d+=1
            elif c in ')]}': d-=1
            elif c==',' and d==1: k+=1
            i+=1
    rest=s[i:].lstrip()
    if rest.startswith('-->') or re.match(r',\s*\[.*?\]\s*-->',rest): k+=2
    elif rest and not rest.startswith(':-'): return None
    return (n,k)
for spec in sys.argv[2:] or [l.split() for l in subprocess.run(['python3','/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/split.py',T],capture_output=True,text=True).stdout.split('\n') if ' again ' in l]:
    f=spec[0].split(':')[0]; n,k=spec[1].split('/'); K=(n,int(k)); p=T+'/library/'+f; t=open(p,encoding='utf-8').read(); L=t.split('\n'); ts=terms(strip(t))
    # each term's lines: from its first to the line before the next term's first, less the comments and blanks at that end
    E=[]
    for i,(ln,s) in enumerate(ts):
        e=ln-1+s.count('\n')
        E.append((ln-1,e,key(s)))
    g=[i for i,x in enumerate(E) if x[2]==K]; first=[g[0]]
    for i in g[1:]:
        if i==first[-1]+1: first.append(i)
        else: break
    rest=[i for i in g if i not in first]; mv=[]
    for i in rest:
        s,e,_=E[i]
        while e+1<len(L) and i+1<len(E) and e+1<E[i+1][0] and L[e+1].strip() and not L[e+1].startswith('%') : e+=1
        c=s
        while c>0 and L[c-1].startswith('%') : c-=1
        mv.append((c,e))
    at=E[first[-1]][1]+1
    blk=[]
    for c,e in mv: blk+=L[c:e+1]
    for c,e in reversed(mv): del L[c:e+1]
    L[at:at]=blk; open(p,'w',encoding='utf-8').write('\n'.join(L)); print(f,n,k,'moved',mv,'to',at)
