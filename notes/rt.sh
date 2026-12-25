#!/bin/sh
# rt.sh TREE OUT FILE [CICILANG FLAGS]: the whole run's self time by predicate (cocolog's flow_run_time/3), OUT; C with no store
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$1; O=$2; F=$(cd $(dirname $3) && pwd)/$(basename $3); shift 3; D=$M/scratch/rt.$$; mkdir -p $D
. $M/env.sh $T; . $S/ci/exports.sh; export HOME=${RT_HOME:-$T.home} CICILANG_JOBS=1
case $F in *.cpp) c=$T/bin/cicilang++ ;; *) c="$T/bin/cicilang --no-kb" ;; esac; CICILANG_GOAL=$D/goal $c "$@" $F
printf ':- use_module(library(cicilang)).\ncp_goal :- %s.\n' "$(cat $D/goal)" > $D/top.pl
sh -c '. $1/test/config.sh; cd $2 && unset RT_X; exec "$C" --local query "use_module(library(flow/debug)), flow_run_time(cp_goal, [source('"'"'$2/top.pl'"'"'), timeout(1500000)], RT), flow_run_time_text(RT, T), open('"'"'$3'"'"', write, S), write(S, T), close(S)"' $T/test/prof.sh $T $D $O > $D/log 2>&1 < /dev/null || tail -3 $D/log; rm -rf $D
