# bb.sh FILE... (in scratch/me/w): for each, the last snapshot whose words are clang's, then blame.py from it to the next; answers in scratch/me/bl/FILE.txt. MODE=r builds and runs
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; cd $M/scratch/me/w; . $M/env.sh $M/end/mine; . $S/ci/exports.sh; B=$M/end/bis
one() { set -- "$1"; f=$1; g=none; n=; for t in ${CH:-A C D F} mine; do case $t in mine) T=$M/end/mine;; *) T=$B/$t;; esac
  if python3 $M/pr.py $T -q ${MODE:+-$MODE} $PWD/$f -- $FL 2>/dev/null | grep -q "^0 of"; then g=$T; n=; else [ -z "$n" ] && [ "$g" != none ] && n=$T; fi; done
  if [ $g = none ]; then echo "right over none" > $M/scratch/me/bl/$f.txt; return; fi; [ -z "$n" ] && { echo "right over mine" > $M/scratch/me/bl/$f.txt; return; }
  echo "$(basename $g) -> $(basename $n)" > $M/scratch/me/bl/$f.txt; BLRUN=${MODE:+1}; export BLRUN; [ -z "$BLRUN" ] && unset BLRUN; timeout 1500 python3 $M/end/blame.py $g $n $f $FL >> $M/scratch/me/bl/$f.txt 2>&1; }
if [ "$1" = -1 ]; then one $2; else printf '%s\n' "$@" | xargs -P 3 -I{} bash $0 -1 {}; fi
