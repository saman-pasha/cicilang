#!/bin/bash
# ma.sh AREA...: merge the areas' heads into this checkout, by words where two sides meet; stops at what is left
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; cd $M/end/mine
for x; do h=$(cat $M/wt/$x/.git/$(sed 's/ref: //' $M/wt/$x/.git/HEAD))
  git -c user.name=Claude -c user.email=noreply@anthropic.com merge -q --no-edit -m "Merge area $x into the stages' tree" $h > /dev/null 2>&1
  if git ls-files -u | grep -q .; then python3 $M/end/wm.py | cut -c1-${W:-2600}; if grep -l '^<<<<<<< \|^>>>>>>> ' $(git diff --name-only --diff-filter=U) /dev/null; then echo "LEFT in $x"; exit 1; fi; git add -A; git -c user.name=Claude -c user.email=noreply@anthropic.com commit -qm "Merge area $x into the stages' tree"; fi
  echo "$x merged: $(git log --oneline -1)"; done
