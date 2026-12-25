#!/usr/bin/env python3
"""net.py TREE [-n N] [-c|-p] [-m] [WORD...] -- the old fixtures' words held to what main 1.6.212 said of them (end/net.json), no clang asked
where they are the same. The gates' chain over the stages of 1.6.196 to 1.6.206 found about a hundred faults that a rule of one form had made in
another's fixture; this is the cheap look for them.
  -n N   a sample of N files (another each time)     WORD   the files whose path holds one of the words
  -c     C files alone     -p  C++ files alone
  -m     (the main session) writes the baseline over TREE
A file whose words changed is asked of clang 23: `BETTER' is clang's now and was not, `OTHER' was not clang's and is not,
`WORSE' was clang's and is no more: mend it before you push. Prints the count last."""
import sys, os, json, random, re, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pr
from concurrent.futures import ThreadPoolExecutor
M = pr.S; BASE = M + '/end/net.json'
def files(tree):
    t = tree + '/test'; r = []
    for d, ds, fs in os.walk(t + '/c'):
        ds[:] = [x for x in ds if x not in ('group196', 'syslib', 'sdk', 'fw', 'roots', 'link', 'deps')]
        r += [d + '/' + f for f in fs if f.endswith(('.c', '.cpp'))]
    r += glob.glob(t + '/cpp/*.cpp'); return sorted(os.path.relpath(f, tree) for f in r)
def flags(f):
    p = os.path.splitext(f)[0]; fl = []
    if os.path.exists(p + '.std'): fl = ['-std=' + open(p + '.std').read().strip().replace('-std=', '')]
    if os.path.exists(p + '.flags'): fl = open(p + '.flags').read().split()
    m = re.match(rb'\s*(?://|/\*)\s*FLAGS:([^\n*]*)', open(f, 'rb').read(400))
    if m: fl += m.group(1).decode().split()
    return fl
def say(tree, rel, clang=False):
    f = tree + '/' + rel; d, b = os.path.split(f); cpp = b.endswith('.cpp'); fl = flags(f)
    if clang: c = ['/usr/lib/llvm-23/bin/clang++', '-stdlib=libc++'] if cpp else ['/usr/lib/llvm-23/bin/clang']; e = dict(os.environ)
    else: c = [tree + '/bin/cicilang++'] if cpp else [tree + '/bin/cicilang', '--no-kb']; e = pr.env(tree)
    s, w = pr.run(c + fl + ['-fsyntax-only', b], d, e, 120, not clang); return ['exit %s' % s] + [x.replace(tree + '/', '') for x in pr.words(w)]
def main():
    A = sys.argv[1:]
    if not A or A[0] in ('-h', '--help'): print(__doc__); return
    tree = os.path.abspath(A.pop(0)); n = 0; make = False; k = None; ws = []
    while A:
        a = A.pop(0)
        if a == '-n': n = int(A.pop(0))
        elif a == '-m': make = True
        elif a in ('-c', '-p'): k = '.c' if a == '-c' else '.cpp'
        else: ws.append(a)
    if make:
        L = files(tree); out = {}
        def mk(r): a = say(tree, r); return r, a, a == say(tree, r, True)
        with ThreadPoolExecutor(pr.N) as ex:
            for r, a, same in ex.map(mk, L): out[r] = [a, same]
        json.dump(out, open(BASE, 'w')); print(len(out), 'files,', sum(1 for v in out.values() if v[1]), "are clang's"); return
    B = json.load(open(BASE)); L = [r for r in sorted(B) if (not k or r.endswith(k)) and (not ws or any(w in r for w in ws)) and os.path.isfile(tree + '/' + r)]
    if n and n < len(L): L = random.sample(L, n)
    c = {'WORSE': 0, 'OTHER': 0, 'BETTER': 0}; import difflib
    def one(r):
        a = say(tree, r)
        if a == B[r][0]: return None
        x = say(tree, r, True); return r, a, ('BETTER' if a == x and not B[r][1] else 'WORSE' if a != x and (B[r][1] or B[r][0][0] == x[0] != a[0]) else 'OTHER' if a != x else None)
    with ThreadPoolExecutor(pr.N) as ex:
        for z in ex.map(one, L):
            if not z or not z[2]: continue
            r, a, w = z; c[w] += 1
            if w == 'BETTER': continue
            print(w, r)
            for d in list(difflib.unified_diff(B[r][0], a, lineterm='', n=0))[2:][:8]: print('   ', d[:200])
            sys.stdout.flush()
    print('%d files: %d worse, %d other, %d better' % (len(L), c['WORSE'], c['OTHER'], c['BETTER']))
main()
