#!/bin/bash
# dbg.sh LIBFILE 'HEAD_PREFIX' 'GOAL to print' FILE FLAGS... : a clause that prints the goal before the first clause that starts with the prefix
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$M/end/mine; lib=$1; head=$2; pr=$3; f=$4; shift 4
rm -f $M/scratch/me/dbg.txt; cp $T/library/$lib $M/scratch/me/dbg.bak
python3 - "$T/library/$lib" "$head" "$pr" $M/scratch/me/dbg.txt <<'P'
import sys
p,h,g=sys.argv[1:4]; s=open(p,encoding='utf-8').read(); i=s.index('\n'+h)+1
s=s[:i]+h+" :- open('"+sys.argv[4]+"', append, Zs), writeq(Zs, "+g+"), nl(Zs), close(Zs), fail.\n"+s[i:]; open(p,'w',encoding='utf-8').write(s)
P
. $M/env.sh $T >/dev/null 2>&1; export CICILANG_NO_IR_CACHE=1
case $f in *.c) timeout 100 $T/bin/cicilang "$@" -fsyntax-only $f 2>&1;; *) timeout 100 $T/bin/cicilang++ "$@" -fsyntax-only $f 2>&1;; esac | grep "rror:" | sed "s/.*w\///" | cut -c1-200 | head -5; [ -f $M/scratch/me/dbg.txt ] && head -${N:-20} $M/scratch/me/dbg.txt | cut -c1-${W:-400}
cp $M/scratch/me/dbg.bak $T/library/$lib
