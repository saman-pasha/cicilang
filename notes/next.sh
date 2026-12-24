#!/bin/sh
# next.sh MINAREAS MAXWAIT [NETN] -- waits until MINAREAS of the areas have given the trunk something since the last stage (or MAXWAIT seconds), then brings T2 to the
# trunk's head and probes the lists of the areas that the new commits touch and the old fixtures whole; prints what differs
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$M/end/T2; n=$1; w=$2; k=${3:-250}; cd $T || exit 2
. $S/ci/exports.sh; export PATH=/usr/lib/llvm-23/bin:$PATH PR_SLOTS=$M/end/slots2 PR_N=4
i=0; while :; do git fetch -q origin main; last=$(git log -1 --format=%H --grep='^main 1\.6\.' origin/main); A=$(git diff --name-only $last..origin/main | sed -n 's,^test/c/group196/\([A-P]\)/.*,\1,p' | sort -u | tr '\n' ' '); set -- $A
  [ $# -ge $n ] && break; [ $i -ge $w ] && [ $# -ge 1 ] && break; [ $i -ge $((w * 2)) ] && { echo "nothing new in the trunk"; exit 0; }; sleep 60; i=$((i + 60)); done
git merge -q --ff-only origin/main || exit 2; echo "head $(git rev-parse --short HEAD), areas $A"; git log --oneline --no-merges $last..HEAD | cut -c1-120 | head -60
python3 $M/undef.py $T; a=$(echo $A | tr ' ' ',')
nice -n -5 python3 $M/lists.py $T -a $a > $M/end/n1.log 2>&1; echo "== lists $a"; tail -1 $M/end/n1.log; grep '^DIFF' $M/end/n1.log | cut -c1-120
nice -n -5 python3 $M/net.py $T -n $k > $M/end/n2.log 2>&1; echo "== net"; tail -1 $M/end/n2.log; grep -A8 '^WORSE' $M/end/n2.log | cut -c1-200 | head -60
