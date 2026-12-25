#!/bin/sh
# lens.sh TREE GOALFILE : which clauses measure long lists: each length/2 of the library counted by its file and line (an overlay of links)
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$1; O=$M/scratch/ovl; rm -rf $O $O.home; mkdir -p $O/library $O.home
for f in $T/*; do b=$(basename $f); [ $b = library ] || [ $b = bin ] || ln -s $f $O/$b; done; cp -r $T/bin $O/bin; for f in $T/library/*; do ln -s $f $O/library/$(basename $f); done
python3 - $T $O <<'P'
import re,sys,glob,os
T,O=sys.argv[1:]
for f in glob.glob(T+'/library/ccl_*.pl'):
    t=open(f,encoding='utf-8').read()
    if len(t)<2000 or 'length(' not in t: continue
    b=os.path.basename(f); out=[]
    for n,l in enumerate(t.split('\n')):
        if not l.startswith('%'): l=re.sub(r"(?<![\w'$])length\(", "xlen('%s:%d', "%(b[4:-3],n+1), l)
        out.append(l)
    os.unlink(O+'/library/'+b); s='\n'.join(out)
    if b=='ccl_infer.pl': s+="\nxlen(I, L, N) :- length(L, N), ( integer(N), N > 500 -> ( nb_current('$xl', X0) -> true ; X0 = [] ), ( select(x(I, C, Q), X0, X1) -> C1 is C + 1, Q1 is Q + N ; X1 = X0, C1 = 1, Q1 = N ), nb_setval('$xl', [x(I, C1, Q1)|X1]) ; true ).\nxlen_report :- ( nb_current('$xl', X) -> true ; X = [] ), findall(Q-I-C, member(x(I, C, Q), X), Ks0), msort(Ks0, Ks), forall(member(K, Ks), ( write(user_error, K), nl(user_error) )).\n"
    open(O+'/library/'+b,'w',encoding='utf-8').write(s)
P
. $M/env.sh $O; . $S/ci/exports.sh; export HOME=$O.home CICILANG_JOBS=1 COCOLOG_LIBRARY=$O/library:$COCOLOG_LIBRARY; cd $(dirname $2)
timeout 1500 $COCOLOG/cocolog --local query "use_module(library(cicilang)), $(cat $2), xlen_report" 2>&1 | tail -30
