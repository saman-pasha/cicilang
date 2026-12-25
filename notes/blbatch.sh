# blbatch.sh "GOOD BAD FILE" ... : blame.py over each, three at a time; answers in scratch/me/bl
M=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m; cd $M/scratch/me/w; O=$M/scratch/me/bl
printf '%s\n' "$@" | xargs -P ${BLP:-3} -I{} sh -c 'set -- {}; p() { case $1 in mine) echo '$M'/end/blsnap;; *) echo '$M'/end/bis/$1;; esac; }; timeout 1200 python3 '$M'/end/blame.py $(p $1) $(p $2) $3 $4 $5 > '$O'/$3.txt 2>&1'
