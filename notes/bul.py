"""bul.py PAT...: each bullet of RULES.md that holds PAT, its first and last line and its text"""
import sys,re
L=open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Gt/RULES.md').read().split('\n')
st=[i for i,l in enumerate(L) if l.startswith(('- ','#')) or not l.strip()]+[len(L)]
for p in sys.argv[1:]:
    for a,b in zip(st,st[1:]):
        t=' '.join(x.strip() for x in L[a:b])
        if p in t: print('@@ %d-%d'%(a+1,b)); print('\n'.join(L[a:b]))
