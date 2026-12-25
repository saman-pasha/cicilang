# addfx.sh MODE FLAGS FILE... : each file into area R's list as mm_NAME (a number before it where the name is taken)
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; m=$1; fl=$2; shift 2; R=$M/end/mine/test/c/group207/R
for f in "$@"; do b=$(basename $f); n=mm_$b; k=2; while [ -f $R/$n ] && ! cmp -s $f $R/$n; do n=mm_$k$b; k=$((k+1)); done; cp $f $R/$n; grep -qF "mended|$m|$n|$fl" $R/LIST || echo "mended|$m|$n|$fl" >> $R/LIST; done
