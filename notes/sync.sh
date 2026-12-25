#!/bin/sh
# sync.sh TREE pull|push -- the areas' common trunk ($M/trunk.git, branch main), a local bare repository.
#   pull   fetches the trunk and merges it into the tree's branch; a conflict leaves the merge open: resolve each file (keep
#          BOTH sides' rules), git add, git commit --no-edit, then probe
#   push   gives the tree's branch to the trunk; where the trunk moved since your last pull and the merge has no conflict it merges by itself
#          and probes 48 lines (a minute or two), then pushes; you need not pull and probe your whole list a second time
M=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m
T=$1; cd "$T" || exit 2; T=$(pwd)
[ -z "$(git status --porcelain -uno)" ] || { echo "sync: the tree has changes that are not committed"; git status --short -uno | head; exit 2; }
git remote get-url trunk >/dev/null 2>&1 || git remote add trunk $M/trunk.git
G="git -c user.name=Claude -c user.email=noreply@anthropic.com"
case $2 in
pull) git fetch -q trunk main || exit 2
      if [ "$(git merge-base HEAD trunk/main)" = "$(git rev-parse trunk/main)" ]; then echo "sync: nothing new in the trunk"; exit 0; fi
      echo "new in the trunk:"; git log --oneline HEAD..trunk/main | cut -c1-110 | head -40
      $G merge --no-edit -q trunk/main && echo "sync: merged" || { echo "sync: CONFLICT in:"; git diff --name-only --diff-filter=U; exit 1; } ;;
push) git fetch -q trunk main   # the probes run with no lock (25 December): two areas may probe at the same time
      if [ "$(git merge-base HEAD trunk/main)" != "$(git rev-parse trunk/main)" ]; then
        echo "sync: the trunk moved; new in it:"; git log --oneline --no-merges HEAD..trunk/main | cut -c1-110 | head -20
        $G merge --no-edit -q trunk/main > /dev/null 2>&1 || { echo "sync: CONFLICT in:"; git diff --name-only --diff-filter=U; git merge --abort; echo "sync: not pushed: pull, resolve, probe your own lines, push"; exit 1; }
        A=$(basename "$T"); echo "sync: merged with no conflict; a short probe of the merged tree"
        for q in "-a $A -c -n 24" "-x $A -c -n 24"; do PR_SLOTS=$M/end/slots PR_N=2 nice -n -5 python3 $M/lists.py "$T" $q > $M/tmp/smoke.$A 2>&1; tail -1 $M/tmp/smoke.$A
          grep -q '^0 of ' $M/tmp/smoke.$A && continue
          grep '^DIFF ' $M/tmp/smoke.$A | grep -vxF -f $M/end/lines.known > $M/tmp/smokebad.$A   # a line that is wrong over the trunk already ($M/end/lines.known, 25 December) stops no push
          { grep -q ' not ok' $M/tmp/smoke.$A || grep -q ' of ' $M/tmp/smoke.$A; } && [ ! -s $M/tmp/smokebad.$A ] && { echo "sync: the wrong lines were wrong over the trunk already"; continue; }
          cut -c1-200 $M/tmp/smokebad.$A | head -20; cut -c1-220 $M/tmp/smoke.$A | head -30; echo "sync: merged and NOT pushed: the lines named first are the merge's; mend them, then push"; exit 1; done
      fi
      git grep -n -e '^<<<<<<< ' -e '^>>>>>>> ' -- library RULES.md test | head -5 | grep . && { echo "sync: a conflict's marks stand in the tree"; exit 1; }
      python3 /tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/undef.py "$T" || { echo "sync: NOT pushed: a call to a predicate that no file defines (a merge kept a call and dropped its clauses); mend it, then push (a functor that is data goes into /tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/undef.ok)"; exit 1; }
      E=$(sh $M/end/syn.sh "$T"); [ -z "$E" ] || { echo "$E"; echo "sync: NOT pushed: the library does not load whole (sh $M/end/syn.sh TREE names each syntax error); mend it, then push"; exit 1; }
      git ls-files | grep -e '/\.cicilang/' -e '\.sum$' -e '\.mac$' -e '\.so$' -e '\.o$' | head -5 | grep . && { echo "sync: scratch in the tree's commits (a cache, an object): git rm --cached them, commit, push again"; exit 1; }
      [ -f $M/end/net.json ] && { nk=$(( $(date +%s) / 7 % 10 + 1 )); timeout 1200 python3 /tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/help/far.py "$T" net $nk/10 > $M/tmp/net.$(basename "$T") 2>&1   # a tenth of the old fixtures, on the helper computer; here where it gives no answer
        grep -q ' files: ' $M/tmp/net.$(basename "$T") || PR_SLOTS=$M/end/slots PR_N=2 nice -n -5 python3 $M/net.py "$T" -n 90 > $M/tmp/net.$(basename "$T") 2>&1; sed -i '/^$/d' $M/tmp/net.$(basename "$T"); tail -1 $M/tmp/net.$(basename "$T")   # the old fixtures (1.6.213)
        grep -q ': 0 worse' $M/tmp/net.$(basename "$T") || { cut -c1-220 $M/tmp/net.$(basename "$T") | grep -A8 '^WORSE' | head -30; echo "sync: NOT pushed: an old fixture lost clang's words; mend it, then push"; exit 1; }; }
      # a fortieth of the C++ programs that are built and run (25 December): the merges until 01:00 had refused 21 of them, and no area saw it
      rk=$(( $(date +%s) / 11 % 40 + 1 )); timeout 1800 python3 /tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/help/far.py "$T" runs $rk/40 > $M/tmp/runs.$(basename "$T") 2>&1
      grep -q ' not ok' $M/tmp/runs.$(basename "$T") && { grep '^test/' $M/tmp/runs.$(basename "$T") | cut -c1-300 | while read -r l; do n=$(basename "${l%% *}" .cpp); grep -qw "$n" $M/end/runs.known 2>/dev/null || echo "$l"; done > $M/tmp/runs.bad.$(basename "$T"); [ -s $M/tmp/runs.bad.$(basename "$T") ] && { cat $M/tmp/runs.bad.$(basename "$T"); echo "sync: NOT pushed: an old C++ program is no longer built or gives another output; mend it, then push (one that the trunk has wrong already, \`far.py TRUNK_TREE exp NAME', goes into $M/end/runs.known)"; exit 1; }; }
      exec 9> $M/trunk.lock; flock 9; git fetch -q trunk main
      if [ "$(git merge-base HEAD trunk/main)" != "$(git rev-parse trunk/main)" ]; then   # it moved while this tree was probed: a merge with no conflict goes in, the main session probes whole lists over the trunk
        echo "sync: the trunk moved while you probed; new in it:"; git log --oneline --no-merges HEAD..trunk/main | cut -c1-110 | head -12
        $G merge --no-edit -q trunk/main > /dev/null 2>&1 || { echo "sync: CONFLICT in:"; git diff --name-only --diff-filter=U; git merge --abort; echo "sync: not pushed: pull, resolve, probe your own lines, push"; exit 1; }
        python3 $M/undef.py "$T" || { echo "sync: NOT pushed: the merge left a call to a predicate that no file defines; mend it, then push"; exit 1; }
      fi
      git push -q trunk HEAD:main && echo "sync: pushed $(git rev-parse --short HEAD)" ;;
*) echo "sync.sh TREE pull|push"; exit 2 ;;
esac
