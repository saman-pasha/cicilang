#!/bin/sh
# save.sh -- every area's work, committed or not, saved on the session's own branch of the remote, and no tree touched:
# one commit whose parents are the last saved commit, the trunk and a snapshot of each area's tree, and whose own tree holds the
# areas' notes (out/: the broken copies, the history's paragraphs, the states), the items and the tools. To get an area back:
#   git log --format='%P' -1 BRANCH; the message names each parent's area
S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; B=claude/nice-bohr-20vvhm
R=/home/user/cicili-lang/.git   # its refs under refs/saves/ alone; the work tree and the branches stay as they are
export GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com
par=""; msg="Saved work, not finished: each area's tree of the Not done work

No gate has run over it; the finished parts are on main. The parents after the first:"
prev=$(git -C $R rev-parse -q --verify refs/saves/saved) && par="-p $prev" && msg="$msg
the last saved commit $(echo $prev | cut -c1-10)"
git -C $R fetch -q --no-tags --update-shallow $M/trunk.git +main:refs/saves/trunk && t=$(git -C $R rev-parse refs/saves/trunk) && par="$par -p $t" && msg="$msg
the trunk $(echo $t | cut -c1-10)"
for d in $M/wt/*/; do
  a=$(basename $d); [ -d $d/.git ] || continue; h=$(git -C $d rev-parse HEAD); ix=$M/end/save.ix; cp $d/.git/index $ix 2>/dev/null
  # a snapshot of the tree by an index of its own: the area's index and files stay as they are
  w=$(cd $d && GIT_INDEX_FILE=$ix git add -A . 2>/dev/null; cd $d && GIT_INDEX_FILE=$ix git write-tree) || { echo "$a: not saved"; continue; }
  mo=""; [ -f $d/.git/MERGE_HEAD ] && { mh=$(cat $d/.git/MERGE_HEAD | head -1); mo="

A MERGE IS OPEN in it: with $mh, the trunk's; files with a conflict's marks: $(git -C $d grep -l -e '^<<<<<<< ' -- . 2>/dev/null | tr '\n' ' '); files that the index still holds as unmerged: $(git -C $d diff --name-only --diff-filter=U | tr '\n' ' ')"; }
  if [ "$w" != "$(git -C $d rev-parse HEAD^{tree})" ]; then h=$(git -C $d commit-tree $w -p $h -m "area $a: its tree with the changes that are not committed$mo"); fi
  [ "$h" = "$(git -C $M/base rev-parse HEAD)" ] && continue
  git -C $d update-ref refs/saves/snap $h && git -C $R fetch -q --no-tags --update-shallow $d/.git +refs/saves/snap:refs/saves/area-$a && par="$par -p $h" && msg="$msg
area $a $(echo $h | cut -c1-10)"
done
W=$M/end/save.tree; rm -rf $W; mkdir -p $W/notes; cp -r $M/out $W/notes/out; mkdir -p $W/notes/items; cp $M/items/*.json $W/notes/items/ 2>/dev/null
cp $M/*.py $M/*.sh $M/*.js $M/implement.args.json $M/*.md $M/end/*.py $M/end/*.sh $W/notes/ 2>/dev/null
find $W -name __pycache__ -prune -exec rm -rf {} +; find $W -size +2M -delete
rm -f $M/end/save.ix; w=$(GIT_DIR=$R GIT_WORK_TREE=$W GIT_INDEX_FILE=$M/end/save.ix sh -c 'git add -A . && git write-tree'); rm -f $M/end/save.ix
c=$(git -C $R commit-tree $w $par -m "$msg

Co-Authored-By: Claude Opus 5 (1M context) <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FUuQ3oBiKs3XpXAEHLCL1F") && git -C $R update-ref refs/saves/saved $c || exit 1
u=$(git -C /home/user/cicili-lang remote get-url origin)
git -C $R push -q -f $u refs/saves/saved:refs/heads/$B && r=$(git -C $R ls-remote $u refs/heads/$B | cut -f1) && [ "$r" = "$c" ] && echo "saved $(echo $c | cut -c1-10) on $B $(date -u +%H:%M)" || { echo "NOT SAVED"; exit 1; }
