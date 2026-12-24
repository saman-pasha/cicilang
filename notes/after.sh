#!/bin/sh
# after.sh AREA COMMIT MAXWAIT -- waits until the trunk holds something of AREA that is after COMMIT (its tree's own commit), or MAXWAIT seconds
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; i=0
while [ $i -lt $3 ]; do git -C $M/trunk.git merge-base --is-ancestor $2 main 2>/dev/null && { echo "the trunk has $2 after $i s"; exit 0; }; sleep 60; i=$((i + 60)); done; echo "waited $3 s for $1's $2"
