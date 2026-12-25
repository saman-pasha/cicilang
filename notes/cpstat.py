#!/usr/bin/env python3
"""cpstat.py TREE AREA... -- each broken copy's OLD text stands exactly once in the tree's file, and each of its fixtures is
there (a merge can move what a copy edits). It runs nothing."""
import sys, os, ast, re
M = os.path.dirname(os.path.abspath(__file__)); T = os.path.abspath(sys.argv[1]); bad = n = 0
for a in sys.argv[2:]:
    p = '%s/out/%s/copies.py' % (M, a)
    if not os.path.isfile(p): print(a, 'has no copies.py'); continue
    ns = {}; exec(compile(open(p).read(), p, 'exec'), ns)
    for c in ns['COPIES']:
        n += 1
        try: i, f, old, new, fx, what = c
        except ValueError: print(a, 'not a six:', str(c)[:80]); bad += 1; continue
        s = open('%s/%s' % (T, f)).read() if os.path.isfile('%s/%s' % (T, f)) else ''
        k = s.count(old)
        if k != 1 or old == new: print(i, f, 'OLD stands %d times' % k if k != 1 else 'OLD is NEW', '|', what[:80]); bad += 1
        for x in fx:
            g = re.fullmatch(r'(grow|moves):(\S+)', x)   # a form of test/grow.sh, a line of its table, or a target of test/moves.sh: area P's costs, which those gates ask
            if g:
                w = '%s/test/%s.sh' % (T, g[1]); t = open(w).read() if os.path.isfile(w) else ''
                if not (re.search(r'(?m)^%s\s+[a-z]' % re.escape(g[2]), t) if g[1] == 'grow' else g[2] in t.split()): print(i, 'no form', x); bad += 1
                continue
            if x.startswith('..'): print(i, 'a path that the run finds not', x); bad += 1
            elif not os.path.isfile('%s/%s' % (T, x)) and not os.path.isfile('%s/test/c/group196/%s/%s' % (T, a, x)): print(i, 'no fixture', x); bad += 1
print('%d of %d not ok' % (bad, n))
