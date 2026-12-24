export const meta = {
  name: 'do-not-done-2',
  description: 'Go on with the Not done items after the pause, an area a tree, in rounds, then try to break each area',
  phases: [
    { title: 'Do', detail: 'rounds of one engineer an area, until its list is empty' },
    { title: 'Break', detail: 'a reviewer an area who tries to break what the rounds did' },
    { title: 'Mend', detail: 'the faults that the reviewer proved' },
  ],
}
const M = args.m
const ROUNDS = args.rounds || 8
const DO = {
  type: 'object', required: ['done', 'left', 'summary'],
  properties: {
    done: { type: 'array', items: { type: 'string' }, description: 'ids of the items that are done now, all rounds, as status.json has them' },
    left: { type: 'array', items: { type: 'object', required: ['id', 'why', 'more'], properties: { id: { type: 'string' }, why: { type: 'string' }, more: { type: 'boolean', description: 'true: a next round can do it; false: it stays, for the reason given' } } } },
    summary: { type: 'string', description: 'what this round did, in ten lines; faults met; what the next round must know' },
  },
}
const FAULTS = {
  type: 'object', required: ['faults', 'summary'],
  properties: {
    summary: { type: 'string' },
    faults: { type: 'array', items: { type: 'object', required: ['title', 'file', 'kind', 'evidence'], properties: {
      title: { type: 'string' }, file: { type: 'string', description: 'the reduction, its whole path' },
      kind: { enum: ['wrong_silent', 'refused_valid', 'accepted_invalid', 'crash', 'words', 'regression', 'cost', 'untrue_record'] },
      evidence: { type: 'string', description: 'the probe line and both sides; whether the base tree has it too' } } } },
  },
}
function doPrompt(a, k, prev) { return `Read ${M}/BRIEF.md whole first, its last part, SINCE THE PAUSE, twice. You are the ENGINEER of area ${a.id}, "${a.name}", round ${k} of at most ${ROUNDS} after the pause of 2026-12-23.

YOUR TREE: ${M}/wt/${a.id} (a clone of 1.6.195 on its branch g196-${a.id}; library/*.so are built). Your out directory: ${M}/out/${a.id}/. Scratch: ${M}/scratch/${a.id}/.
YOUR LIST: ${M}/items/${a.id}.json, made by the triage, with the reductions under ${M}/items/${a.id}/. THE STATUS: ${M}/out/${a.id}/status.json, a JSON object
{ID: {"s": "done" | "left" | "stale" | "stays", "why": "..."}}; you and the rounds before you keep it. Read it, the last commits of your
tree (git log --stat -15) and ${M}/out/${a.id}/hist.md first: an earlier round may have been cut by a restart of the box in the middle of an
item (git status, git stash list), so look before you go on.
THE TRUNK: pull at the start of the round, pull and push after every 3 to 5 items and at the end (the brief's section of the trunk). It has main's 1.6.213, the mends of the gates' chain: your FIRST work of round 1 is that merge, whole and right -- main's mends of 1.6.207 to 1.6.212 stand after it, \`lists.py YOUR_TREE -a ${a.id},R\` and \`net.py YOUR_TREE -c\` say 0 not ok and 0 worse -- and its push, before any new item.
THEN the lines \`MISSED ${a.id}\` of ${M}/copies-missed-1.6.209.md, if there are any (the brief says how), THEN the items.
${prev ? 'THE ROUND BEFORE YOU SAID: ' + prev : ''}
${a.hint || ''}

DO AS MANY ITEMS AS YOU CAN IN THIS ROUND, the whole list in the end: the owner asked for all of them. Order: wrong_silent, refused_valid,
accepted_invalid, symbol_abi, then words, feature and cost; and by CLUSTER, so that one change of the code mends many. Prefer the general rule
that clang has over a case for each form. An XL item is not a reason to skip: plan it, do it in parts, commit each part that is right.
Items of class by_design or owner_decides, and stale ones, need no code: mark them (stale ones leave the Not done list by your edit of RULES.md).
"stays" is only for what cannot be done here (no machine for it, or the owner must decide), or what you tried and proved worse than its absence;
its why says which.

For each item or cluster: the reduction, the code, the probe against clang 23, the forms beside it (the brief names them), the old fixtures
that the rule can reach (find them with grep in test/c, test/c/run, test/cpp, test/cpp/run, test/ccllib, and run some 10 to 40 of them:
\`python3 ${M}/exp.py YOUR_TREE FILES...\` holds run fixtures to their .expect files, pr.py holds words to clang), then the fixture
with its LIST line, the broken copy in copies.py, the RULES.md edit, the hist.md paragraph, status.json, and a commit. Keep the status file true
after every item: the box may restart at any time and only what is written stays.
TIME: a pr.py call of 40 C files takes about 15 s; C++ over a cold home a minute for the first file. Do not wait on long runs; put files in one call.
When you have done what this round can hold (a full context's worth of work), answer with the whole list's state.` }
function breakPrompt(a, sum) { return `Read ${M}/BRIEF.md whole first, its last part twice. You are the REVIEWER of area ${a.id}, "${a.name}". An engineer changed the compiler in the tree ${M}/wt/${a.id}
(git log --first-parent --no-merges badc788.. there shows its commits, beside the other areas' that it merged from the trunk; ${M}/out/${a.id}/hist.md, copies.py and status.json say what was done). You change nothing in that tree.
The engineer's last words: ${sum}

TRY TO BREAK IT. For each new rule write new small programs, not the engineer's: valid programs that the rule might refuse or build wrong (the worst fault), invalid ones
that it should name, the forms beside (a shadowing local or parameter, a block, a loop, a member function, a template's instance, a header, a macro, another order,
other types and widths, C and C++, -std=c99/c11/c23 and c++17/20/23/26, -O0 and -O2). Hold each to clang 23 with ${M}/pr.py (many files in one call), and where a DIFF
shows ask the base tree ${M}/base too: a fault that the base has as well is a "words" or the like of the old list and is reported only when it is grave.
Run also \`python3 ${M}/net.py ${M}/wt/${a.id}\` whole (the old fixtures' words, a WORSE is a "regression") and some 60 run fixtures that the changed predicates can reach by ${M}/exp.py, C++ ones over <sstream>, <vector>, <map>, <string> and <functional> among them. The gates' chain found last time: an error lost by the build that goes on, so that a wrong program was built with no word; a rule of the program's code that reached the library's; a valid program refused by a rule for an invalid one; the words of an own header held to the file's lines. Look for each of these four here first.
Check the records too: three claims of hist.md and of the RULES.md edits at random against a probe; a false one is an "untrue_record".
Put your files under ${M}/scratch/${a.id}rev/. Report only faults that you proved, each with its file; none is a good answer if it is true.` }
function mendPrompt(a, faults) { return `Read ${M}/BRIEF.md whole first. You are the ENGINEER of area ${a.id}, "${a.name}", in the tree ${M}/wt/${a.id} (branch g196-${a.id}); ${M}/out/${a.id}/ has status.json, hist.md and copies.py. A reviewer
proved these faults of the area's changes. Mend each at its cause (or take the rule that makes it out, if it cannot be made right), with a fixture and a broken copy where the mend adds a guard, true the records (RULES.md, hist.md, status.json),
commit, probe again all the area's fixtures (every LIST line), net.py whole and the faults' files, and pull and push the trunk (the brief's section of the trunk).
THE FAULTS:
${JSON.stringify(faults, null, 1)}` }

const res = await pipeline(args.areas,
  async a => {
    let prev = '', last = null, dry = 0, doneN = -1
    for (let k = 1; k <= ROUNDS; k++) {
      const r = await agent(doPrompt(a, k, prev), { label: `do:${a.id}${k}`, phase: 'Do', schema: DO })
      if (!r) { dry++; if (dry > 1) break; continue }
      last = r; prev = r.summary
      const more = r.left.filter(x => x.more).length
      log(`${a.id} round ${k}: ${r.done.length} done, ${more} to go, ${r.left.length - more} stay`)
      if (!more) break
      if (r.done.length === doneN) { dry++; if (dry > 1) break } else dry = 0
      doneN = r.done.length
    }
    return last
  },
  async (r, a) => {
    if (!r) return null
    let f = null
    for (let k = 1; k <= 2; k++) {
      f = await agent(breakPrompt(a, r.summary) + (k > 1 ? '\nThis is the second review: the faults of the first were mended (see the last commits); look at the mends and at what the first review did not reach.' : ''), { label: `break:${a.id}${k}`, phase: 'Break', schema: FAULTS })
      if (!f || !f.faults.length) break
      log(`${a.id}: the review ${k} proved ${f.faults.length} faults`)
      const m = await agent(mendPrompt(a, f.faults), { label: `mend:${a.id}${k}`, phase: 'Mend', schema: DO })
      if (m) r = m
    }
    return { area: a.id, done: r.done.length, left: r.left, summary: r.summary, lastReview: f && f.summary }
  })
return res
