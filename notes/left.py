"""left.py WMOUT [FROM TO] [W]: the conflicts that wm.py left, each side's changes of the base by words"""
import re,sys,difflib
t=open(sys.argv[1],encoding='utf-8').read(); a=int(sys.argv[2]) if len(sys.argv)>2 else 1; b=int(sys.argv[3]) if len(sys.argv)>3 else 999; W=int(sys.argv[4]) if len(sys.argv)>4 else 260
tk=lambda s:re.findall(r'\w+|\s+|[^\w\s]',s)
def d(P,Q):
    P,Q=tk(P),tk(Q); o=[]; sm=difflib.SequenceMatcher(None,P,Q,autojunk=False)
    for q,a1,a2,b1,b2 in sm.get_opcodes():
        if q=='equal': continue
        x=''.join(P[a1:a2]); y=''.join(Q[b1:b2]); c=''.join(P[max(0,a1-6):a1])
        o.append('…%s{-%s-}{+%s+}'%(c[-30:],x if len(x)<W else x[:W//2]+' ~~~ '+x[-W//2:],y if len(y)<W*2 else y[:W]+' ~~~ '+y[-W:]))
    return '\n     '.join(o)
L=re.split(r'\n(?==== LEFT )',t); n=0
for x in L:
    m=re.match(r'=== LEFT (\S+) (#\d+)\n--- ours\n(.*?)--- base\n(.*?)--- theirs\n(.*)\Z',x,re.S)
    if not m: continue
    n+=1
    if n<a or n>b: continue
    f,k,o,bs,th=m.groups(); th=re.split(r'\n(?=BY WORDS )',th)[0]
    print('######## %d %s %s'%(n,f,k)); print('  BASE: %r'%bs[:200]); print('  OURS: '+d(bs,o)); print('  THEIRS: '+d(bs,th))
