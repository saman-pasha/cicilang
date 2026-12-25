# lens.py MIN [PREDS] : the debug tree where each call of member/2, memberchk/2, append/3, ... over a list of MIN or more is written to dbg.txt by its place
import re,glob,subprocess,sys
S='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad'; M=S+'/m'; d=M+'/end/bis/dbg/library'
subprocess.run(['python3',M+'/end/dbgsync.py'],check=False)
N=int(sys.argv[1]); PS={'member':2,'memberchk':2,'append':1,'nth1':2,'length':1,'last':1,'findall':0,'nb_setval':2,'sort':1,'exclude':2,'msort':1,'keysort':1}
if len(sys.argv)>2: PS={k:v for k,v in PS.items() if k in sys.argv[2].split(',')}
for f in glob.glob(d+'/ccl_*.pl'):
    if re.search('neon|ia32|attrs|uninames|bidrt|cpu',f): continue
    L=open(f,encoding='utf-8').read().split('\n'); ch=False
    for i,l in enumerate(L):
        if l.startswith('%'): continue
        c=l
        for P in PS:
            if P=='findall': continue
            c=re.sub(r"(?<![A-Za-z0-9_$'])"+P+r"\(", "zl_%s('%s:%d', "%(P,f.split('/')[-1][:-3].replace('ccl_',''),i+1), c)
        if c!=l: L[i]=c; ch=True
    if ch: open(f,'w',encoding='utf-8').write('\n'.join(L))
o=open(d+'/ccl_infer.pl','a',encoding='utf-8')
o.write("\nzl_long(L, K, K) :- !.\nzl_long([_|T], K0, K) :- nonvar(T), K1 is K0 + 1, zl_long(T, K1, K).\nzl_note(I, L) :- ( nonvar(L), zl_long(L, 0, %d) -> dbgw(I) ; true ).\n"%N)
A={'member':('A, B','B'),'memberchk':('A, B','B'),'append':('A, B, C','A'),'nth1':('A, B, C','B'),'length':('A, B','A'),'last':('A, B','A'),'nb_setval':('A, B','B'),'sort':('A, B','A'),'msort':('A, B','A'),'keysort':('A, B','A'),'exclude':('A, B, C','B')}
for P in PS:
    if P in A: a,l=A[P]; o.write("zl_%s(I, %s) :- zl_note(I, %s), %s(%s).\n"%(P,a,l,P,a))

o=open(d+"/ccl_infer.pl","a",encoding="utf-8"); o.write("zl_append(_, A, B) :- append(A, B).\nzl_sort(I, K, O, A, B) :- zl_note(I, A), sort(K, O, A, B).\n"); o.close()
