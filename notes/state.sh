#!/bin/sh
# state.sh -- the state of the work in some lines
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m
date -u +%H:%M; uptime | sed 's/.*load/load/'; free -m | sed -n 2p; df -h $S | tail -1
tail -2 $M/end/save.log 2>/dev/null
git -C /home/user/cicili-lang fetch -q origin main; echo "origin/main: $(git -C /home/user/cicili-lang log -1 --format='%h %s' origin/main | cut -c1-80)"
echo "trunk since the last stage:"; git -C $M/trunk.git log --no-merges --format='  %h %ar %s' $(git -C $M/trunk.git log -1 --format=%H --grep='^stage 1\.6\.' main)..main | cut -c1-170
for d in $M/wt/*/; do a=$(basename $d); [ -d $d/.git ] || continue; n=$(git -C $d rev-list --count --no-merges badc788..HEAD); st=$(python3 -c "
import json,collections,sys
try: d=json.load(open('$M/out/$a/status.json'))
except Exception as e: print('-'); sys.exit()
print(dict(collections.Counter((v.get('s') if isinstance(v,dict) else str(v)) for v in d.values())))"); i=$(python3 -c "
import json
try: d=json.load(open('$M/items/$a.json')); print(len([x for x in d if x.get('cls') not in ('by_design','needs_mac','stale')]))
except Exception as e: print('?')"); echo "$a: $n commits, last $(git -C $d log -1 --format=%ar), ahead of the trunk $(GIT_ALTERNATE_OBJECT_DIRECTORIES=$M/trunk.git/objects git -C $d rev-list --count --no-merges $(git -C $M/trunk.git rev-parse main)..HEAD); of $i items: $st"; done
echo "cocolog runs older than 20 minutes (whose reader may be gone):"; ps -eo pid,ppid,pgid,etimes,time,args | awk '$4>1200' | grep "[c]ocolog --local" | cut -c1-230
