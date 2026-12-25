#!/bin/bash
# got.sh : the helpers' answers to the jobs c1..c7 over 1.6.218 and what each does now
K=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/help
for n in 1 2 3; do cd $K/b$n; git fetch -q origin claude/helper-$n; git reset -q --hard FETCH_HEAD; grep -aE " c[0-9] " out/SUM | grep -a 5c87027d | sed "s/^/helper $n: /" | cut -c1-260; echo "helper $n now: $(head -1 out/NOW | cut -c1-160) ($(git log -1 --format=%cd --date=format:%H:%M))"; done
