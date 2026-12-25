# drv.sh TREE 'WORD|WORD' : the driver gate's checks of the words, run here; the answer in end/drv.out
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; . $M/env.sh $1; . $S/ci/exports.sh; PATH=/usr/lib/llvm-23/bin:$PATH; export HOME=$M/scratch/me/drv/home; mkdir -p $HOME; cd $1; DRIVER_ONLY="$2" timeout 3000 bash test/driver.sh
