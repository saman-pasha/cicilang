#!/bin/sh
# calls.sh TREE FILE PRED/N [CICILANG FLAGS]: how often each clause (file:line) calls PRED, over a warm build of FILE (an overlay of links)
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$1; F=$2; P=$3; shift 3; O=$M/scratch/ovc.$$; mkdir -p $O/library
for f in $T/*; do b=$(basename $f); [ $b = library ] || [ $b = bin ] || ln -s $f $O/$b; done; cp -r $T/bin $O/bin; for f in $T/library/*; do ln -s $f $O/library/$(basename $f); done
python3 - $T $O $P <<'Q'
import re,sys,glob,os
T,O,P=sys.argv[1:]; W0='( member(A, As), is_list(A), length(A, W1), W1 > 1 -> W = W1 ; W = 1 )' if os.environ.get('WEIGH') else '( xc_size(As, W) )' if os.environ.get('SIZE') else 'W = 1, nonvar(As)'; name,n=P.rsplit('/',1); n=int(n); q=name if re.fullmatch(r"[a-z]\w*",name) else "'%s'"%name
for f in glob.glob(T+'/library/ccl_*.pl'):
    t=open(f,encoding='utf-8').read()
    if name+'(' not in t and q+'(' not in t: continue
    b=os.path.basename(f); out=[]; ch=False
    for k,l in enumerate(t.split('\n')):
        if not l.startswith('%'):
            m=re.sub(r"(?<![\w'$])"+re.escape(q)+r"\(", "xcall('%s:%d', "%(b[4:-3],k+1), l)
            if l.startswith(q+'('): m=q+'('+m[m.index(', ')+2:]   # the head of its own clause
            ch|=m!=l; l=m
        if os.environ.get('NOREC') and l.startswith(q+'('): l=l.replace("xcall('%s:%d', "%(b[4:-3],k+1), q+'(')   # NOREC
        out.append(l)
    if ch: os.unlink(O+'/library/'+b); open(O+'/library/'+b,'w',encoding='utf-8').write('\n'.join(out))
p=O+'/library/ccl_infer.pl'; s=open(p,encoding='utf-8').read(); vs=['A%d'%i for i in range(n)]
s+="\nxcall(I%s) :- ( nb_current('$xc', X0) -> true ; X0 = t ), xc_w([%s], W), xc_add(X0, I, W, X1), nb_setval('$xc', X1), %s(%s).\n"%(''.join(', '+v for v in vs),', '.join(vs),q,', '.join(vs))
for k in range(1,8):
    if k!=n: ws=', '.join('A%d'%i for i in range(k)); s+="xcall(I, %s) :- %s(%s).\n"%(ws,q,ws)
s+="xc_size(T, 1) :- \\+ compound(T), !.\nxc_size(T, N) :- T = [H|R], !, xc_size(H, A), xc_size(R, B), N is A + B + 1.\nxc_size(T, N) :- T =.. [_|As], xc_size(As, N).\n"
s+="xc_w(As, W) :- "+W0+".\nxc_add(X0, I, W, X1) :- ( X0 == t -> list_to_assoc([I-W], X1) ; get_assoc(I, X0, C) -> C1 is C + W, put_assoc(I, X0, C1, X1) ; put_assoc(I, X0, W, X1) ).\nxc_report :- ( nb_current('$xc', X), X \\== t -> assoc_to_list(X, Ps) ; Ps = [] ), findall(C-I, member(I-C, Ps), Ks0), msort(Ks0, Ks), forall(member(C-I, Ks), ( write(user_error, C-I), nl(user_error) )).\n"
if os.path.islink(p): os.unlink(p)
open(p,'w',encoding='utf-8').write(s)
Q
. $M/env.sh $T; . $S/ci/exports.sh; export HOME=$M/scratch/ovc.home COCOLOG_LIBRARY=$O/library:$COCOLOG_LIBRARY; mkdir -p $HOME
case $F in *.cpp) c=$O/bin/cicilang++ ;; *) c="$O/bin/cicilang --no-kb" ;; esac; rm -f $O/goal; CICILANG_GOAL=$O/goal $c "$@" -c $F -o $O/x.o
timeout 1500 $COCOLOG/cocolog --local query "use_module(library(cicilang)), $(cat $O/goal), xc_report" 2>&1 | tail -${TOP:-25}; rm -rf $O
