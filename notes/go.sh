#!/bin/bash
# go.sh VERSION "TITLE" "PROBES words" : mine to the trunk, the stage to main
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; cd $M/end/mine; git add RULES.md; bash $M/end/push.sh "$2" 2>&1 | tail -1
cd $M/end/T && git fetch -q origin main && git merge -q --ff-only FETCH_HEAD && rm -rf $M/end/T.home; cd /tmp; (setsid nohup python3 $M/end/stage.py $1 "PROBES $3" > $M/end/stage.out 2>&1 < /dev/null &); for i in $(seq 1 25); do sleep 3; grep -q "the trunk has the stage\|Error\|rror:" $M/end/stage.out && break; done; tail -2 $M/end/stage.out
