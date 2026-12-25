#!/bin/sh
# bis.sh NAME GOOD BAD DIR FILE 'WORDS' [FLAGS] : the first trunk commit over which FILE (of DIR in the newest tree) gives WORDS; each step -fsyntax-only
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; N=$1; T=$M/scratch/bis.$N; F=$5; W=$6; FL=$7
[ -d $T ] || git -C $M/end/mine worktree add -q --detach -f $T $3; cd $T || exit 1
rm -rf $M/scratch/bisf.$N; cp -r $M/end/mine/$4 $M/scratch/bisf.$N; . $M/env.sh $T; . $S/ci/exports.sh; HOME=$T.home; export HOME
cat > $M/scratch/bis.$N.sh <<X
#!/bin/sh
W="$W"
cp $M/end/mine/library/*.so $T/library/; rm -rf $T.home; mkdir -p $T.home; cd $M/scratch/bisf.$N
case $F in *.cpp) c=$T/bin/cicilang++ ;; *) c="$T/bin/cicilang" ;; esac
timeout 300 \$c $FL -fsyntax-only $F > $M/scratch/bis.$N.out 2>&1; [ \$? = 124 ] && exit 125
if grep -qF "\${W#!}" $M/scratch/bis.$N.out; then f=1; else f=0; fi
case "\$W" in !*) exit \$((1 - f)) ;; *) exit \$f ;; esac
X
git bisect start $3 $2 >/dev/null 2>&1; git bisect run sh $M/scratch/bis.$N.sh 2>&1 | grep -E "is the first bad|^[0-9a-f]{40}|Author|error|bad|    " | tail -12
git bisect log | tail -30 > $M/scratch/bis.$N.log
