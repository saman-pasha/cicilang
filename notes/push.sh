#!/bin/bash
# push.sh TITLE : syntax, undefined names, commit, merge, push of the trunk clone
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; cd $M/end/mine
(timeout 100 sh $M/end/syn.sh $M/end/mine; timeout 60 python3 $M/undef.py $M/end/mine) 2>&1 | tail -8
git add -A library test && git -c user.name=Claude -c user.email=noreply@anthropic.com commit -qm "$1" -m "Co-Authored-By: Claude Opus 5 (1M context) <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FUuQ3oBiKs3XpXAEHLCL1F"
flock -w 50 $M/trunk.lock sh -c 'git fetch -q origin main && git -c user.name=Claude -c user.email=noreply@anthropic.com merge -q --no-edit FETCH_HEAD && git push -q origin HEAD:main && echo pushed'
