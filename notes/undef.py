#!/usr/bin/env python3
"""undef.py TREE -- a predicate of the library that a clause calls and that no file defines (a merge that kept a call and dropped the clauses). Names, not arities; two seconds."""
import sys, re, glob, os
T = sys.argv[1]; defs = set(); calls = {}
def strip(t):   # comments, strings and quoted atoms out, the lines kept
    o = []; i = 0; n = len(t)
    while i < n:
        c = t[i]
        if c == '%': j = t.find('\n', i); i = n if j < 0 else j; continue
        if t.startswith('/*', i): j = t.find('*/', i); j = n if j < 0 else j + 2; o.append('\n' * t.count('\n', i, j)); i = j; continue
        if c == '0' and i + 2 < n and t[i+1] == "'" and not (i and (t[i-1].isalnum() or t[i-1] == '_')): i += 4 if t[i+2] == '\\' else (4 if t[i+2:i+4] == "''" else 3); o.append('0'); continue
        if c in '\'"`':
            j = i + 1
            while j < n:
                if t[j] == '\\': j += 2; continue
                if t[j] == c:
                    if j + 1 < n and t[j+1] == c: j += 2; continue
                    break
                j += 1
            o.append('Q' + '\n' * t.count('\n', i, j)); i = j + 1; continue
        o.append(c); i += 1
    return ''.join(o)
P = r'(?:cpp|ccl|ck|ir|dr|pp)_\w*'
for f in sorted(glob.glob(T + '/library/*.pl')):
    t = strip(open(f, encoding='utf-8', errors='replace').read())
    start = True; ln = 1
    for l in t.split('\n'):
        m = re.match('(' + P + r')\b', l)
        if m: defs.add(m.group(1))
        for m in re.finditer(r'(?<![\w$])(' + P + r')(?=\()', l): calls.setdefault(m.group(1), '%s:%d' % (os.path.basename(f), ln))
        ln += 1
t = open(T + '/module/cicilang.cicili', encoding='utf-8', errors='replace').read(); defs |= set(re.findall(P, t)); t = open(T + '/module/ccl_llvm.cicili', encoding='utf-8', errors='replace').read(); defs |= set(re.findall(P, t))
ok = set(open(os.path.dirname(os.path.abspath(__file__)) + '/undef.ok').read().split())   # functors of terms that are data
bad = sorted((w, n) for n, w in calls.items() if n not in defs | ok)
for w, n in bad: print('%s: %s is defined in no file' % (w, n))
sys.exit(1 if bad else 0)
