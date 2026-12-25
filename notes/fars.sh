# fars.sh ID...: waits for the helpers' answers of those jobs and prints each one's head
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; F=$S/help/far; left="$*"
while [ -n "$left" ]; do n=""; ( flock -w 60 9; for b in 1 2 3; do git -C $F fetch -q --no-tags origin "+refs/heads/claude/helper-$b:refs/tips/m$b"; done ) 9> $S/help/far.lock
 for i in $left; do o=""; for b in 1 2 3; do git -C $F cat-file -e refs/tips/m$b:out/$i.txt 2>/dev/null && o=$b; done; if [ -n "$o" ]; then git -C $F show refs/tips/m$o:out/$i.txt > $S/m/end/Gprobe/$i.txt; echo "$i: $(head -1 $S/m/end/Gprobe/$i.txt | cut -c1-200)"; else n="$n $i"; fi; done; left=$n; [ -n "$left" ] && sleep 30; done
