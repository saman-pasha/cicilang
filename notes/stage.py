#!/usr/bin/env python3
"""stage.py VERSION PROBES -- a stage of the Not done work into main: the integration tree T at the trunk's head gets the version,
the reader's and the lowering's numbers, HISTORY's row and entry (the trunk's commits since the last stage, their own words) and
CLAUDE.md's versions, is committed and given to the trunk; then the repository takes T's tree, the module is rebuilt and
commit.sh pushes it to main, and the trunk takes main's commit as a parent. PROBES: what was probed, in words."""
import sys, os, re, subprocess, textwrap
V, PROBES = sys.argv[1], sys.argv[2]; S = '/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad'; M = S + '/m'; T = M + '/end/T'; R = '/home/user/cicili-lang'
ENV = dict(os.environ, GIT_AUTHOR_NAME='Claude', GIT_AUTHOR_EMAIL='noreply@anthropic.com', GIT_COMMITTER_NAME='Claude', GIT_COMMITTER_EMAIL='noreply@anthropic.com')
def sh(c, d=T, ok=False):
    r = subprocess.run(c, shell=True, cwd=d, env=ENV, capture_output=True, text=True)
    if r.returncode and not ok: sys.exit('FAILED: %s\n%s%s' % (c, r.stdout[-1500:], r.stderr[-1500:]))
    return r.stdout.strip()
def rd(p): return open(T + '/' + p, encoding='utf-8').read()
def wr(p, s): open(T + '/' + p, 'w', encoding='utf-8').write(s)
def sub1(s, a, b):
    if s.count(a) != 1: sys.exit('stands %d times: %s' % (s.count(a), a[:80]))
    return s.replace(a, b)
assert not sh('git status --porcelain -uno'), 'T is not clean'
last = sh("git log -1 --format=%H --grep='^stage 1\\.6\\.'", ok=True) or 'badc788'
P = '.'.join(V.split('.')[:2] + [str(int(V.split('.')[2]) - 1)])
subs = [l for l in sh('git log --reverse --no-merges --format=%%s%%x01%%b%%x02 %s..HEAD' % last).split('\x02') if l.strip()]
subs = [x.replace('\x01', '\n').strip() for x in subs]; subs = [x for x in subs if not re.match(r'\d+\.\d+\.\d+: |stage \d', x)]; assert subs, 'nothing new in the trunk'
areas = sorted(set(re.findall(r'group196/([A-P])/', sh('git diff --name-only %s..HEAD' % last))))
# the versions
s = rd('module/cicilang.cicili'); wr('module/cicilang.cicili', sub1(s, '"%s"' % P, '"%s"' % V))
def bump(p, pred, why):
    s = rd(p); m = re.search(r'^%s\((\d+)\)\.   %% (\d+) \(([0-9.]+)\): ' % pred, s, re.M); n = int(m.group(1)) + 1
    wr(p, s[:m.start()] + '%s(%d).   %% %d (%s): %s. %s (%s): ' % (pred, n, n, V, why, m.group(2), m.group(3)) + s[m.end():]); return n
why = "a stage of the Not done work (HISTORY.md's %s names each change of it), so what an older version kept is read and built again" % V
rn = bump('library/ccl_syntax.pl', 'ccl_reader_version', why); ln = bump('library/ccl_ir.pl', 'ccl_lowering_version', why)
s = rd('CLAUDE.md'); m = re.search(r'At [0-9.]+ the versions are: the module [0-9.]+ (.*?)the reader (\d+) (.*?)the lowering (\d+) ', s, re.S)
wr('CLAUDE.md', s[:m.start()] + 'At %s the versions are: the module %s %sthe reader %d %sthe lowering %d ' % (V, V, m.group(1), rn, m.group(3), ln) + s[m.end():])
# the history
h = rd('HISTORY.md'); w = lambda t, i='', j='': textwrap.fill(' '.join(t.split()), 120, initial_indent=i, subsequent_indent=j, break_long_words=False, break_on_hyphens=False)
row = '| %s | a stage of the whole Not done list (area%s %s), saved while the work goes on, each change named in its entry | %s; THE GATES AND THE CHAIN DID NOT RUN YET: they run once, over the finished list (the owner\'s word) |\n' % (V, 's' if len(areas) > 1 else '', ', '.join(areas), PROBES)
k = h.index('| %s | ' % P); k = h.index('\n', k) + 1; h = h[:k] + row + h[k:]
e = ['\n## %s — the Not done list, a stage\n' % V, w("**%s: A STAGE OF THE WHOLE NOT DONE LIST, COMMITTED WHILE THE WORK GOES ON** (the owner's words: \"Pull repos, rebuild, do all the not done tasks, gates and chains only at end\", then \"Often commit and push to prevent suddenly lost the work\"). The list's items were each reduced and asked of clang 23 over 1.6.195, and divided by their causes among eleven areas, A to K; `test/c/group196/AREA/LIST` names each area's probes, a line a program, and `test/lists.sh` holds each to clang's own run. A rule of this work carries the number 1.6.196 in RULES.md and in the library, the work's first, whichever stage brought it to main. This stage holds what area%s %s gave: " % (V, 's' if len(areas) > 1 else '', ', '.join(areas))), '']
for i, x in enumerate(subs):
    t, _, b = x.partition('\n'); b = '\n'.join(l for l in b.split('\n') if not re.match(r'(Co-Authored-By|Claude-Session)', l))
    e.append(w('%d. %s%s' % (i + 1, t, (' ' + b) if b.strip() else ''), '', ' ' * len('%d. ' % (i + 1))))
e += ['', w('What was seen of it: %s. No gate, no broken copy and no chain ran over it, so nothing here is claimed GREEN; they run once, over the finished list.' % PROBES), '']
if len(sys.argv) > 3 and sys.argv[3].endswith('.all.md'): e += [open(sys.argv[3], encoding='utf-8').read()]   # the parts' own notes, as they stand
elif len(sys.argv) > 3: e += [w(x) + '\n' for x in open(sys.argv[3], encoding='utf-8').read().split('\n\n') if x.strip()]   # what else belongs to the stage's entry
wr('HISTORY.md', h.rstrip('\n') + '\n' + '\n'.join(e))
for f in ('lists.sh',):
    if not os.path.exists(T + '/test/' + f): sys.exit('no test/' + f)
subprocess.run('true', shell=True); sh('git add -A'); bad = [l for l in sh('git diff --cached --name-only --diff-filter=A').split('\n') if re.search(r'(\.cicilang/|\.sum$|\.mac$|\.so$|\.o$|\.log$)', l)]
if bad: sys.exit('scratch: %s' % bad[:5])
sh('git commit -q -m "stage %s"' % V); print('T at', sh('git rev-parse --short HEAD'), 'reader', rn, 'lowering', ln, 'areas', areas, len(subs), 'changes')
# main
sh('git fetch -q origin main && git merge -q --ff-only origin/main', R)
# main's head must be in T's history, or T's tree would take another session's commit back: merge it into the trunk first
if subprocess.run('git fetch -q --update-shallow %s/.git HEAD && git merge-base --is-ancestor $(git -C %s rev-parse HEAD) FETCH_HEAD || git merge-base --is-ancestor $(git -C %s rev-parse HEAD) HEAD' % (R, R, R), shell=True, cwd=T, env=ENV).returncode: sys.exit('main has commits that the trunk has not: merge origin/main into the trunk first')
assert not sh('git status --porcelain', R), 'the repository is not clean'
sh('git fetch -q --update-shallow %s/.git HEAD && git read-tree -m -u HEAD FETCH_HEAD' % T, R)
sh('HOME=/root CICILI=/root/Projects/GitHub/cicili COCOLOG=/root/Projects/GitHub/cocolog sh module/build.sh > %s/end/build.log 2>&1' % M, R)
v = sh('. %s/env.sh %s && bin/cicilang --version' % (M, T), R); print(v.split('\n')[0]); assert V in v, 'the module does not say ' + V
msg = '%s: a stage of the whole Not done list, area%s %s: %d changes, each named in HISTORY.md, probed against clang 23; the chain runs once over the finished list\n\nCo-Authored-By: Claude Opus 5 (1M context) <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01FUuQ3oBiKs3XpXAEHLCL1F\n' % (V, 's' if len(areas) > 1 else '', ', '.join(areas), len(subs))
open(M + '/end/msg', 'w').write(msg); print(sh('cd /tmp && HOME=/root sh %s/n/commit.sh %s %s/end/msg HISTORY.md CLAUDE.md' % (S, V, M)))
sh('git fetch -q --update-shallow %s/.git HEAD' % R); mc = sh('git rev-parse FETCH_HEAD')
if sh('git rev-parse FETCH_HEAD^{tree}') != sh('git rev-parse HEAD^{tree}'): sys.exit("main's tree is not T's")
c = sh('git commit-tree HEAD^{tree} -p HEAD -p %s -m "main %s"' % (mc, V)); sh('git reset -q --hard ' + c)
for _ in range(5):
    if subprocess.run('git push -q origin HEAD:main', shell=True, cwd=T, env=ENV).returncode == 0: print('the trunk has the stage'); break
    sh('git fetch -q origin && git merge -q --no-edit origin/main')
