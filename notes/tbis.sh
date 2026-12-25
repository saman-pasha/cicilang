#!/bin/bash
# tbis.sh FILE LIMIT GOOD BAD : the commit of the trunk where FILE's build begins to take more than LIMIT s
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; f=$(readlink -f $1); d=$M/end/bis/tb; rm -rf $d; git clone -q -s $M/end/mine $d; cd $d; . $M/env.sh $d; . $S/ci/exports.sh; export CICILANG_NO_IR_CACHE=1
cat > $d.t <<T
#!/bin/bash
cp $M/end/mine/library/*.so $d/library/; $d/bin/cicilang --no-kb -c $f -o /dev/null > /dev/null 2>&1; TIMEFORMAT='%U'; t=\$( { time timeout 60 $d/bin/cicilang --no-kb -c $f -o /dev/null > /dev/null 2>&1; } 2>&1 | tail -1 ); echo "\$(git log -1 --format='%h %s' | cut -c1-80) \$t"; awk -v t=\$t 'BEGIN{exit !(t < $2)}'
T
chmod +x $d.t; git bisect start $4 $3 > /dev/null 2>&1; timeout 1500 git bisect run $d.t 2>&1 | grep -E "^[0-9a-f]{8,10} |first bad"; rm -rf $d
