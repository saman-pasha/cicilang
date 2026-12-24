#!/usr/bin/env python3
"""again.py TREE LOG -- the lines that lists.py's LOG calls DIFF, asked again over TREE"""
import sys, os, difflib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import lists, pr
from concurrent.futures import ThreadPoolExecutor
T = os.path.abspath(sys.argv[1]); w = set(l[5:].strip() for l in open(sys.argv[2]) if l.startswith('DIFF '))
L = [i for i in lists.lines(T) if ('%s %s' % (i[0], i[1])).strip() in w]; print(len(w), 'wanted', len(L), 'found', flush=True); bad = 0
with ThreadPoolExecutor(pr.N) as x:
    for it, c, m in x.map(lambda i: lists.run(T, i), L):
        if c is None: continue
        bad += 1; print('DIFF %s %s' % (it[0], it[1])); print('\n'.join('    ' + l for l in difflib.unified_diff(c, m, lineterm='', n=0) if not l.startswith(('---', '+++')))[:1500], flush=True)
print('%d of %d not ok' % (bad, len(L)))
