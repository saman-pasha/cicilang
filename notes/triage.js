export const meta = {
  name: 'triage-not-done',
  description: 'Give each item of the Not done list a reduction and hold 1.6.195 to clang 23 on it',
  phases: [{ title: 'Triage', detail: 'one agent an area: a file an item, probed, classed, its code found' }],
}
const M = args.m
const AREAS = args.areas
const SCHEMA = {
  type: 'object',
  required: ['area', 'items', 'summary'],
  properties: {
    area: { type: 'string' },
    summary: { type: 'string', description: 'what you found in ten lines: counts by class, the clusters that one change of the code would mend together, surprises' },
    items: {
      type: 'array',
      items: {
        type: 'object',
        required: ['id', 'line', 'title', 'state', 'cls', 'effort', 'files'],
        properties: {
          id: { type: 'string', description: 'area letter and number, A1' },
          line: { type: 'integer', description: 'the line of nd.txt where the item stands' },
          title: { type: 'string', description: 'under 110 characters' },
          state: { enum: ['confirmed', 'stale', 'partly', 'unprobed'], description: 'stale: right already' },
          cls: { enum: ['wrong_silent', 'refused_valid', 'accepted_invalid', 'words', 'symbol_abi', 'cost', 'feature', 'needs_mac', 'owner_decides', 'by_design'] },
          effort: { enum: ['S', 'M', 'L', 'XL'] },
          files: { type: 'array', items: { type: 'string' }, description: 'the reductions, by their path under items/' },
          code: { type: 'string', description: 'the predicates and files that own it, one line' },
          cluster: { type: 'string', description: 'a short word shared by the items that one change would mend' },
          note: { type: 'string', description: 'one or two sentences: what clang does and what we do, what stands in the way' },
        },
      },
    },
  },
}
phase('Triage')
const r = await parallel(AREAS.map(a => () => agent(
`Read ${M}/BRIEF.md whole first. You are the TRIAGE agent of area ${a.id}, "${a.name}". You change no code.

Your part of the Not done list is these line ranges of ${M}/nd.txt (read them with sed -n; each bullet holds MANY items -- each
form, word or limit that a sentence names is an item of its own): ${a.lines}
${a.hint || ''}

For EACH item:
1. Write the smallest file that shows it, under ${M}/items/${a.id}/, named ITEMID_word.c or .cpp (with its headers beside it, in a
   directory of its own where it needs several files; flags in a first line comment "// FLAGS: ..."). A program with a main that
   prints what matters is best where the item is about code; -fsyntax-only's words where it is about words.
2. Probe it with \`python3 ${M}/pr.py ${M}/base ...\` (-r for programs, -k for the store's faults), MANY FILES IN ONE CALL. Look at
   both sides: is the record true for 1.6.195 and clang 23? An item that is right already is "stale". Where the record's words do not
   let you write the form, try two or three readings of it, then say "unprobed" with why.
3. Class it. wrong_silent (a program built wrong with no word) is the worst; then refused_valid; accepted_invalid; symbol_abi;
   words; feature; cost. needs_mac only where no probe on this Linux box can show it (cicilang takes --target=arm64-apple-macos15 and
   makes objects and IR here, so most can). owner_decides only where the text says so. by_design where the text says that it is meant
   so by the owner's rule.
4. Find the code that owns it: grep the predicates in ${M}/base/library/*.pl and RULES.md (30 seconds each, no deep study), and group
   items that ONE change would mend by a shared cluster word.
5. effort: S under an hour of a strong engineer who knows the file, M half a day, L a day or two, XL a design of its own.

While you probe, forms BESIDE the item that are wrong too get items of their own (id like ${a.id}31+), with their file: the list is not
complete. Do not spend more than about 25 such.
THE BOX MAY RESTART AT ANY TIME: write the items as a JSON list (the schema's fields) to ${M}/items/${a.id}.json after every ten items or so
(the file is what the next agents read), and FIRST LOOK WHETHER IT EXISTS: then an earlier agent of this area was stopped, its items
stand, and you go on where it stopped. When the file is whole, answer.`,
  { label: `triage:${a.id}`, phase: 'Triage', schema: SCHEMA })))
return r.map((x, i) => x ? { area: AREAS[i].id, summary: x.summary, n: x.items.length,
  items: x.items.map(t => [t.id, t.state, t.cls, t.effort, t.cluster || '', t.title].join(' | ')) } : { area: AREAS[i].id, failed: true })
