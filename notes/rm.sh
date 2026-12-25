# rm.sh [-s STD] FILE... : built and run, mine against clang 23, in my own slots
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; F=; while [ $# -gt 0 ]; do [ "$1" = -- ] && { shift; break; }; F="$F $1"; shift; done
PR_SLOTS=$S/slots.me PR_N=2 python3 $M/pr.py ${T:-$M/end/mine} -q -r $F -- "$@"
