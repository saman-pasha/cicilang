#!/usr/bin/env python3
"""runcopies.py TREE [-a A,B] [-o ID,ID] [-j N] -- every broken copy of the areas (out/<area>/copies.py) over TREE: the copy's
OLD text replaced by NEW in a tree of a worker's own, its fixtures' LIST lines run, CAUGHT where one of them is no longer clang's.

A worker's tree is a copy of TREE without .git; its home is a copy of the warm home TREE.home; what a copy's run writes in it
is taken out after it, and a copy that no line catches is asked again over an empty home (a summary kept before hides a fault of
the reader). Each result goes to end/copies.log as a line `CAUGHT|MISSED|BAD area id fixture what', so a run goes on where the
last one stopped (-f: from the start)."""
import sys, os, re, shutil, time, threading, subprocess
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import pr, lists
from concurrent.futures import ThreadPoolExecutor
M = pr.S; LOG = M + '/end/Gprobe/copies.log'
def load(areas):
    r = []
    for a in areas:
        p = '%s/out/%s/copies.py' % (M, a)
        if not os.path.isfile(p): continue
        ns = {}; exec(compile(open(p).read(), p, 'exec'), ns); r += [(a,) + tuple(c) for c in ns['COPIES']]
    return r
def main():
    A = sys.argv[1:]; T = os.path.abspath(A.pop(0)); areas = list('ABCDEFGHIJK'); only = None; J = 4; fresh = False
    while A:
        x = A.pop(0)
        if x == '-a': areas = A.pop(0).split(',')
        elif x == '-o': only = A.pop(0).split(',')
        elif x == '-j': J = int(A.pop(0))
        elif x == '-f': fresh = True
    C = load(areas); L = lists.lines(T); by = {}
    for it in L:
        if it[2]: by.setdefault((it[0], os.path.basename(it[2][2])), []).append(it)
    done = set()
    if os.path.isfile(LOG) and not fresh:
        for l in open(LOG):
            q = l.split(None, 3)
            if len(q) >= 3 and q[0] == 'CAUGHT': done.add((q[1], q[2]))
    todo = [c for c in C if (c[0], c[1]) not in done and (not only or c[1] in only)]
    print('%d copies, %d to run' % (len(C), len(todo))); sys.stdout.flush(); lock = threading.Lock(); free = []
    for i in range(J):
        w = '%s/end/Gw%d' % (M, i); shutil.rmtree(w, ignore_errors=True); shutil.rmtree(w + '.home', ignore_errors=True)
        subprocess.check_call('mkdir -p %s && cd %s && tar cf - --exclude=.git --exclude=KB . | tar xf - -C %s && { [ -d %s.home ] && cp -a %s.home %s.home || mkdir -p %s.home; }' % (w, T, w, T, T, w, w), shell=True)
        free.append(w)
    ref = {}   # clang's side is the same for every copy: pr.one asks it again each time, which costs little beside cicilang
    def say(k, c, fx, why):
        with lock:
            l = '%s %s %s %s | %s' % (k, c[0], c[1], fx, why); print(l); sys.stdout.flush(); open(LOG, 'a').write(l + '\n')
    def one(c):
        a, i, f, old, new, fxs, what = c
        with lock: w = free.pop()
        p = w + '/' + f; s = None
        try:
            s = open(p, encoding='utf-8').read()
            if s.count(old) != 1: say('BAD', c, '-', 'OLD stands %d times' % s.count(old)); return
            open(p, 'w', encoding='utf-8').write(s.replace(old, new)); its = []
            for x in fxs:
                k = by.get((a, os.path.basename(x))) if '/' not in x else [y for y in L if y[2] and os.path.abspath(y[2][2]).endswith('/' + x)]   # a path's own lines, in any area's list, by their mode
                its += k if k else [(a, x, ('?', 'w', '%s/test/c/group196/%s/%s' % (w, a, os.path.basename(x)) if '/' not in x else w + '/' + x, []))]
            for again in (False, True):
                if again: shutil.rmtree(w + '.home'); os.makedirs(w + '.home')
                t0 = time.time() - 1
                for it in its:
                    q = it[2]; q = (q[0], q[1], q[2].replace(T, w), q[3]); _, x, y = lists.run(w, (it[0], it[1], q))
                    if x is not None or (x is None and y is not None):
                        say('CAUGHT', c, os.path.basename(q[2]), what[:90]); return
                if not again and not any(re.search(r'ccl_(syntax|include|pp|cpp|xid|infer|ir|check|driver)', f) for _ in (0,)): break
            say('MISSED', c, ','.join(fxs), what[:120])
        except Exception as e: say('BAD', c, '-', repr(e)[:160])
        finally:
            if s is not None: open(p, 'w', encoding='utf-8').write(s)
            for d, _, fs in os.walk(w + '.home'):   # what the broken copy kept is gone
                for x in fs:
                    q = os.path.join(d, x)
                    try:
                        if os.path.getmtime(q) >= t0: os.remove(q)
                    except (OSError, UnboundLocalError): pass
            if not os.path.isdir(T + '.home'): pass
            elif not os.path.isdir(w + '.home/.cicilang/cpp') and os.path.isdir(T + '.home/.cicilang/cpp'):
                shutil.rmtree(w + '.home', ignore_errors=True); subprocess.call(['cp', '-a', T + '.home', w + '.home'])
            with lock: free.append(w)
    with ThreadPoolExecutor(J) as ex: list(ex.map(one, todo))
    r = [l.split(None, 1)[0] for l in open(LOG)] if os.path.isfile(LOG) else []
    print({k: r.count(k) for k in ('CAUGHT', 'MISSED', 'BAD')})
if __name__ == '__main__': main()
