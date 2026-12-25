# one.sh TREE ARGS... : a run of TREE's cicilang (cicilang++ for .cpp) with every word of it
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; P=/root/Projects/GitHub; T=$1; shift
export CICILI=$P/cicili COCOLOG=$P/cocolog ZIGURATIP=$P/ZiguratIP ZIGURATIP_HOME=$P/ZiguratIP/home LD_LIBRARY_PATH=$P/ZiguratIP/home/lib LLVM=/usr/lib/llvm-23 CL_SOURCE_REGISTRY=$P/cicili/: CICILANG_NO_IR_CACHE=1 PATH=$P/.ci-bin:$PATH HOME=$T.home
mkdir -p $HOME; ulimit -v 2867200; B=cicilang; for a in "$@"; do case $a in (*.cpp) B=cicilang++;; esac; done
exec timeout 300 $T/bin/$B "$@" < /dev/null
