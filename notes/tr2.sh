# tr2.sh: bis/Gtr2 is the trunk's head alone
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T2=$M/end/bis/Gtr2; rm -rf $T2; mkdir -p $T2
git -C $M/trunk.git archive main bin library module | tar xf - -C $T2; cp $M/end/bis/preG/library/*.so $T2/library/; git -C $M/trunk.git log --oneline -1 main
