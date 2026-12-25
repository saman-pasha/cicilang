# callers.py PRED ARITYARGS... : the debug tree with each call of PRED( numbered by file and line, every 20th call printed to scratch/me/dbg.txt
import re,glob,subprocess,sys
S='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad'; M=S+'/m'; d=M+'/end/bis/dbg/library'
subprocess.run(['python3',M+'/end/dbgsync.py'],check=True)
P=sys.argv[1]; K=int(sys.argv[2]); N=int(sys.argv[3]) if len(sys.argv)>3 else 20
for f in glob.glob(d+'/*.pl'):
    L=open(f,encoding='utf-8').read().split('\n'); ch=False
    for i,l in enumerate(L):
        if l.startswith('%'): continue
        c=re.sub(r"(?<![A-Za-z0-9_$'])"+re.escape(P)+r"\(", lambda m: m[0] if m.start()==0 and l.startswith(P+'(') else "zz_%s('%s:%d', "%(P,f.split('/')[-1][:-3].replace('ccl_',''),i+1), l)
        if c!=l: L[i]=c; ch=True
    if ch: open(f,'w',encoding='utf-8').write('\n'.join(L))
A=', '.join('A%d'%i for i in range(K))
s=open(d+'/ccl_cpp_expr.pl',encoding='utf-8').read()
s+="\nzz_%s(I, A0, A1, A2) :- ( nonvar(A1), ( A1 = call(_, _) ; A1 = stmt_expr(_) ; A1 = bin(_, _, _) ) -> functor(A1, F, _), dbgw(I-F) ; true ), %s(A0, A1, A2).\n"%(P,P)
open(d+'/ccl_cpp_expr.pl','w',encoding='utf-8').write(s)
