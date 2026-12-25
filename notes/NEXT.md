# Where the work stands (25 December 2026, 19:35 UTC; version 1.6.218 on main, 5c87027d)

HISTORY.md's entry of 1.6.218 names what is open, at its "What is open after 1.6.218". The trunk (m/trunk.git) and main have one tree.
The three helpers (branches claude/helper-1..3) run over 5c87027d, by their queues, with no word from the main session:
  helper 1: gate flow, gate libcxx, gate cross, copies 1/3
  helper 2: gate cpp, gate reader, gate compile, copies 2/3
  helper 3: gate ccllib, driver, objects, proof, moves, grow, copies 3/3
Each answer is out/cN.txt of the helper's branch, a line of it in out/SUM; `bash m/end/got.sh' prints them.
Kept by the owner in Not done (RULES.md, Target machines), not to be begun without a word: riscv64, mingw, i386 (G158, D29).
Next: read them, mend what is red, asked by its own gate alone; mend the missed copies; cocolog's latest master with its pins; the chain; the Mac job
with `only'; then the queues' `end', the helpers' branches deleted, their sessions archived.
Part N1's list of probed faults: m/scratch/docs; those with an n1_ program in test/c/group207/R are done.
