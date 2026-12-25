#!/bin/bash
# tm.sh FILE... : processor seconds of each build over mine
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=${T:-$M/end/mine}; . $M/env.sh $T; . $S/ci/exports.sh; export CICILANG_NO_IR_CACHE=1
for f in "$@"; do c=$T/bin/cicilang; case $f in *.cpp) c=$T/bin/cicilang++;; esac; TIMEFORMAT="$(basename $f) %U s"; time (ulimit -v 8000000; timeout 60 $c --no-kb ${FL:-} -c $f -o /dev/null > /dev/null 2>&1); done
