#!/usr/bin/env python3
"""lists.py -- every LIST line of the areas' fixtures (test/c/group196/<area>/LIST) against clang 23, by pr.py's own runs.

  python3 lists.py TREE [-a A,B,...] [-x A,...] [-c] [-n N] [-v]

-a  these areas alone      -x  all but these      -c  C files alone (no C++, whose library headers cost)
-n  a sample of N lines (another sample each time)      -v  the lines that are the same too
The modes: w the words of -fsyntax-only, l those of -c, r the built program too, k over the store; and with no clang to judge
(the safe part, ccllib) e the program's output held to NAME.expect beside it, f a refusal's words (error, warning, note, as
pr.py writes them) held to NAME.expect.
Prints each line that is not clang's with the difference, then the count."""
import sys, os, random, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pr
from concurrent.futures import ThreadPoolExecutor
def lines(tree, only=None, skip=()):
    r = []; g = tree + '/test/c/group196'
    for a in sorted(os.listdir(g)) if os.path.isdir(g) else []:
        if (only and a not in only) or a in skip or not os.path.isfile('%s/%s/LIST' % (g, a)): continue
        for i, l in enumerate(open('%s/%s/LIST' % (g, a))):
            l = l.rstrip('\n')
            if not l.strip() or l.startswith('#'): continue
            p = l.split('|')
            if len(p) < 3: r.append((a, l, None)); continue
            r.append((a, l, (p[0], p[1].strip(), '%s/%s/%s' % (g, a, p[2].strip()), p[3].split() if len(p) > 3 else [])))
    d = tree + '/test/c/group207/R'   # the forms that the merged stages broke (1.6.207 to 1.6.209), every area's: area R
    if os.path.isfile(d + '/LIST') and not (only and 'R' not in only) and 'R' not in skip:
        for l in open(d + '/LIST'):
            p = l.rstrip('\n').split('|')
            if len(p) > 2: r.append(('R', l.rstrip('\n'), (p[0], p[1].strip(), d + '/' + p[2].strip(), p[3].split() if len(p) > 3 else [])))
    return r
def run(tree, it):
    a, l, p = it
    if not p: return it, ['the line is not TOPIC|MODE|FILE|FLAGS'], []
    t, m, f, fl = p
    if not os.path.isfile(f): return it, ['no such file'], []
    def o(**k): d = dict(r=False, q=False, o=False, l=False, k=False, c=[], f=fl, t=120); d.update(k); return d
    if m in ('e', 'f'):   # no clang can judge these: NAME.expect holds the program's output (e), or the words of the refusal (f)
        import tempfile, shutil
        d, b = os.path.split(f); cpp = b.endswith('.cpp'); e = pr.env(tree); x = os.path.splitext(f)[0] + '.expect'
        if not os.path.isfile(x): return it, ['no ' + os.path.basename(x)], []
        x = open(x).read(); td = tempfile.mkdtemp(prefix='li', dir=pr.S + '/tmp'); c = [tree + '/bin/cicilang++'] if cpp else [tree + '/bin/cicilang', '--no-kb']
        try:
            if m == 'f':
                s, w = pr.run(c + fl + ['-c', b, '-o', td + '/x.o'], d, e, 120); me = ['exit %s' % s] + pr.words(w); xs = ['exit 1'] + [re.sub(r'^cicilang(\+*): ', r'clang\1: ', q) for q in x.split('\n') if q.strip()]
                return (it, None, None) if me == xs else (it, xs, me)
            s, w = pr.run(c + fl + [b, '-lm', '-lpthread', '-o', td + '/x'], d, e, 400 if cpp else 120)
            if s != 0: return it, x.split('\n'), ['build: %s' % s] + pr.words(w)
            s, w = pr.run([td + '/x'], d, e, 60); me = w.split('\n') + (['exit %s' % s] if s != 0 else [])
            return (it, None, None) if me == x.split('\n') else (it, x.split('\n'), me)
        finally: shutil.rmtree(td, ignore_errors=True)
    ms = {'w': [o()], 'l': [o(l=True)], 'r': [o(r=True)], 'k': [o(k=True), o(k=True), o(k=True, r=True)]}.get(m)
    if not ms: return it, ['no such mode'], []
    for x in ms:
        _, c, me = pr.one(tree, f, x)
        if c != me: return it, c, me
    return it, None, None
def run1(tree, it):   # a line whose program is not there is a line that differs, not the run's end
    try: return run(tree, it)
    except (FileNotFoundError, OSError) as e: return it, ['?'], [repr(e)[:160]]
def main():
    A = sys.argv[1:]
    if not A or A[0] in ('-h', '--help'): print(__doc__); return
    tree = os.path.abspath(A.pop(0)); only = None; pat = None; skip = (); c = v = False; n = 0
    while A:
        a = A.pop(0)
        if a == '-a': only = A.pop(0).split(',')
        elif a == '-x': skip = A.pop(0).split(',')
        elif a == '-p': pat = A.pop(0).split(',')
        elif a == '-c': c = True
        elif a == '-v': v = True
        elif a == '-n': n = int(A.pop(0))
    L = lines(tree, only, skip)
    if c: L = [x for x in L if not x[2] or x[2][2].endswith('.c')]
    if pat: L = [x for x in L if any(p in str(x[1]) for p in pat)]
    if n and n < len(L): L = random.sample(L, n)
    os.makedirs(pr.S + '/tmp', exist_ok=True); bad = 0; import difflib
    with ThreadPoolExecutor(pr.N) as ex:
        for it, a, m in ex.map(lambda x: run1(tree, x), L):
            if a is None:
                if v: print('SAME', it[0], it[1])
                continue
            bad += 1; print('DIFF', it[0], it[1])
            for d in list(difflib.unified_diff(a, m, lineterm='', n=0))[2:][:12]: print('   ', d[:220])
            sys.stdout.flush()
    print('%d of %d not ok' % (bad, len(L)))
if __name__ == '__main__': main()
