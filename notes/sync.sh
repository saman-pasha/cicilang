#!/bin/sh
# sync.sh TREE pull|push -- the areas' common trunk ($M/trunk.git, branch main), a local bare repository.
#   pull   fetches the trunk and merges it into the tree's branch; a conflict leaves the merge open: resolve each file (keep
#          BOTH sides' rules), git add, git commit --no-edit, then probe
#   push   gives the tree's branch to the trunk; refused where the trunk moved since your last pull: pull again
M=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m
T=$1; cd "$T" || exit 2
[ -z "$(git status --porcelain -uno)" ] || { echo "sync: the tree has changes that are not committed"; git status --short -uno | head; exit 2; }
git remote get-url trunk >/dev/null 2>&1 || git remote add trunk $M/trunk.git
G="git -c user.name=Claude -c user.email=noreply@anthropic.com"
case $2 in
pull) git fetch -q trunk main || exit 2
      if [ "$(git merge-base HEAD trunk/main)" = "$(git rev-parse trunk/main)" ]; then echo "sync: nothing new in the trunk"; exit 0; fi
      echo "new in the trunk:"; git log --oneline HEAD..trunk/main | cut -c1-110 | head -40
      $G merge --no-edit -q trunk/main && echo "sync: merged" || { echo "sync: CONFLICT in:"; git diff --name-only --diff-filter=U; exit 1; } ;;
push) git fetch -q trunk main; [ "$(git merge-base HEAD trunk/main)" = "$(git rev-parse trunk/main)" ] || { echo "sync: the trunk moved: pull first"; exit 1; }
      git grep -n -e '^<<<<<<< ' -e '^>>>>>>> ' -- library RULES.md test | head -5 | grep . && { echo "sync: a conflict's marks stand in the tree"; exit 1; }
      git ls-files | grep -e '/\.cicilang/' -e '\.sum$' -e '\.mac$' -e '\.so$' -e '\.o$' | head -5 | grep . && { echo "sync: scratch in the tree's commits (a cache, an object): git rm --cached them, commit, push again"; exit 1; }
      git push -q trunk HEAD:main && echo "sync: pushed $(git rev-parse --short HEAD)" ;;
*) echo "sync.sh TREE pull|push"; exit 2 ;;
esac
