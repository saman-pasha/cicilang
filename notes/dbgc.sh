#!/bin/bash
# dbgc.sh LIBFILE 'HEAD_PREFIX' 'CONJUNCTION with Zs bound to a stream' FILE FLAGS : as dbg.sh, the goal run
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$M/end/mine; lib=$1; head=$2; g=$3; f=$4; shift 4
rm -f $M/scratch/me/dbg.txt; cp $T/library/$lib $M/scratch/me/dbg.bak
python3 - "$T/library/$lib" "$head" "$g" $M/scratch/me/dbg.txt <<'P'
import sys
p,h,g=sys.argv[1:4]; s=open(p,encoding='utf-8').read(); i=s.index('\n'+h)+1
s=s[:i]+h+" :- open('"+sys.argv[4]+"', append, Zs), ( catch(("+g+"), Ze, (writeq(Zs, Ze))) -> true ; write(Zs, ' FAILED') ), nl(Zs), close(Zs), fail.\n"+s[i:]; open(p,'w',encoding='utf-8').write(s)
P
. $M/env.sh $T >/dev/null 2>&1; export CICILANG_NO_IR_CACHE=1
timeout 100 $T/bin/cicilang++ "$@" -fsyntax-only $f 2>&1 | grep "rror:" | cut -c1-200 | head -5; [ -f $M/scratch/me/dbg.txt ] && head -${N:-20} $M/scratch/me/dbg.txt | cut -c1-${W:-400}
cp $M/scratch/me/dbg.bak $T/library/$lib
