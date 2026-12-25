#!/bin/bash
# lp.sh FILE [N] : self time by predicate of a build of FILE over mine (test/prof.sh's view), the first N
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=${T:-$M/end/mine}; f=$(readlink -f $1); D=$M/scratch/me/lp.$$; mkdir -p $D; . $M/env.sh $T; . $S/ci/exports.sh; export CICILANG_JOBS=1
c=$T/bin/cicilang; case $f in *.cpp) c=$T/bin/cicilang++;; esac
CICILANG_GOAL=$D/goal $c -std=c++20 -fsyntax-only $f > /dev/null 2>&1; { echo ":- use_module(library(cicilang))."; echo "cp_goal :- $(cat $D/goal)."; } > $D/top.pl
q="use_module(library(flow/debug)), flow_run_time(cp_goal, [source('$D/top.pl'), timeout(1500000)], RT), flow_run_time_text(RT, T), open('$D/rt.txt', write, S), write(S, T), close(S)"
sh -c '. $1/test/config.sh; cd $2; exec "$C" --local query "$3"' $T/test/prof.sh $T $D "$q" < /dev/null > $D/o 2>&1; head -${2:-25} $D/rt.txt || tail -5 $D/o; rm -rf $D
