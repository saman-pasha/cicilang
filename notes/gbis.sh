# gbis.sh FILE GOOD BAD [FLAGS]: the commit of the trunk where FILE's words stop to be clang's
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; f=$(readlink -f $1); g=$2; b=$3; shift 3; d=$M/end/bis/gb.$(basename $f); rm -rf $d; git clone -q -s $M/end/mine $d || exit 1; cd $d
cat > $d.t <<T
#!/bin/bash
cp $M/end/mine/library/*.so $d/library/; T=$d timeout 60 sh $M/end/q.sh $f -- $* 2>/dev/null < /dev/null | grep -q '^0 of'
T
chmod +x $d.t; git bisect start $b $g > /dev/null 2>&1; git bisect run $d.t > $d.log 2>&1; git bisect log | tail -3; git log -1 --format='%h %s' refs/bisect/bad; rm -rf $d $d.home
