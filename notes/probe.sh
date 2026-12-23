#!/bin/sh
# probe.sh N AREAS -- the probes of a stage over the integration tree at the trunk's head: every line of the lists of AREAS (A,B:
# those that the stage brings), 60 lines of the others by chance, an eighth of the C
# run fixtures and a sixtieth of the C++ ones, a different part each N; end/pr.log gets three counts
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$M/end/T; N=$1; cd $M
mkdir -p end/slots; export PR_SLOTS=$M/end/slots PR_N=2 PYTHONUNBUFFERED=1; renice -n -5 -p $$ > /dev/null
git -C $T pull -q --ff-only; rm -rf $T.home; git -C $T log -1 --oneline > end/pr.log
{ python3 lists.py $T -a $2; python3 lists.py $T -x $2 -n 60; } > end/p1.log 2>&1 &
python3 exp.py $T $(ls $T/test/c/run/*.c | awk "NR%8==$N%8") > end/p2.log 2>&1 &
python3 exp.py $T $(ls $T/test/cpp/run/*.cpp | grep -v "/std\|lib" | awk "NR%60==$N") > end/p3.log 2>&1 &
wait
for i in 1 2 3; do grep ' not ok$' end/p$i.log >> end/pr.log; done; grep -h '^DIFF\|BUILD\|OUTPUT' end/p?.log | cut -c1-200 | head -20 >> end/pr.log; cat end/pr.log
