# The work is paused by the owner's word (2026-12-23, 23:45 UTC): "Push everything and pause works until i tell you"

Nothing runs and nothing is scheduled. Go on only when the owner says so.

## Where everything is
- main: the finished stages, each probed against clang 23, no gate and no chain since 1.6.191.
- claude/nice-bohr-20vvhm: the unfinished work, one commit whose parents are the trunk and each area's tree (committed or not; the message names
  them); its own tree, notes/, holds the areas' records (out/: status.json, hist.md, copies.py), the items and the tools (BRIEF.md, sync.sh,
  pr.py, lists.py, implement.js, probe.sh, stage.py, runcopies.py, state.sh, todo.md and this file).
- On the box, if it is still there: scratchpad/m/wt/<area> (the trees as they stood), scratchpad/m/trunk.git.

## The open merges when it stopped
C with 781d8f7 (area B's), D and F with aadfaea (main 1.6.203): their files are resolved in part (no marks stand), not added. Finish or
`git merge --abort` and merge again; the next round's engineer looks at git status first.

## How to go on
1. The same box: Workflow({scriptPath: "<scratchpad>/m/implement.js", resumeFromRunId: "wf_05565fd6-daa", args: implement.args.json}); the areas' first
   rounds begin again as fresh agents that read status.json, hist.md and the tree. Area P: a new agent with out/P/hist.md.
2. A new box: fetch the backup branch; make trunk.git and wt/<area> from the parents that its message names; copy notes/ to scratchpad/m.
3. Then as before: probe.sh, stage.py, save.sh each 30 minutes; at the end todo.md, the flow gate, runcopies.py, the chain once.
