#!/bin/sh
# syn.sh TREE: the library's syntax errors, and its clauses whose head is no predicate's (two lines that a merge joined)
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=$(cd $1 && pwd); . $M/env.sh $T; . $S/ci/exports.sh
cd $T; export HD_T=$T COCOLOG_LIBRARY=$T/library:$COCOLOG_LIBRARY
timeout 300 $COCOLOG/cocolog --local query "use_module(library(cicilang)), true" 2>&1 < /dev/null | grep -i "error\|warn" | cut -c1-250
timeout 300 $COCOLOG/cocolog --local query "ensure_loaded('$M/end/heads.pl'), hd_all" 2>&1 < /dev/null | grep '^ccl_\|rror' | cut -c1-250
