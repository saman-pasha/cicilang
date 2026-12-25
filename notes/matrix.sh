# matrix.sh OUT FILE... (cwd: the files' directory; FL flags): which snapshot is clang's for each file
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; o=$1; shift; : > $o
for t in b212 end/bis/Ah end/bis/Bh end/bis/Ch end/bis/Dh end/bis/Eh end/bis/Fh end/bis/Gh end/bis/Hh end/bis/Ih end/bis/Jh end/bis/Kh end/bis/A end/bis/C end/bis/D end/bis/F end/bis/mP end/bis/mC end/bis/mJ end/bis/mE; do
 echo "$(basename $t): $(T=$M/$t sh $M/end/q.sh "$@" -- $FL 2>&1 | grep '^DIFF' | awk '{print $2}' | tr '\n' ' ')" >> $o; done; echo done >> $o
