#!/bin/bash
# at.sh COMMIT FILE FLAGS... : a file's build at a commit of the trunk, its exit
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; c=$1; f=$(readlink -f $2); shift 2; d=$M/end/bis/at.$c
[ -d $d ] || { git clone -q -s -n $M/end/mine $d && cd $d && git checkout -q $c && cp $M/end/mine/library/*.so library/; }
. $M/env.sh $d; . $S/ci/exports.sh; cd /; r=$(timeout 170 $d/bin/cicilang++ "$@" -c $f -o /dev/null 2>&1 | grep -E " error: " | head -1 | cut -c1-160); echo "$c ${r:-right}"
