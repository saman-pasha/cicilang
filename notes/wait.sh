#!/bin/sh
# wait.sh AREAS -- ends when one of the areas of the regular expression has 5 or more commits in the trunk since the last stage, 15 minutes after the first
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; g="git -C $M/trunk.git"
n() { $g log --no-merges --format=%s $($g log -1 --format=%H --grep='^stage 1\.6\.' main)..main | grep -cE "^(area )?($1):|1\.6\.196 \(($1)\)|^A?rea ($1):|^Area ($1):"; }
until [ "$(n "$1")" -ge 5 ]; do sleep 60; done; sleep 900
$g log --no-merges --format='%h %ar %s' $($g log -1 --format=%H --grep='^stage 1\.6\.' main)..main | cut -c1-120 | head -70
