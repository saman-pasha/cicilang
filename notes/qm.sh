# q.sh FILE... [-- FLAGS] : words of clang 23 and of mine's, the differences alone
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; T=${T:-$M/end/mine}; . $M/env.sh $T; . $S/ci/exports.sh; F=; while [ $# -gt 0 ]; do [ "$1" = -- ] && { shift; break; }; F="$F $1"; shift; done
PR_SLOTS=$S/slots.me PR_N=2 python3 $M/pr.py $T -q $F -- "$@"
