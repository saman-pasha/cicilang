#!/usr/bin/env python3
"""runcopies.py TREE [-a A,B] [-o ID,ID] [-j N] -- every broken copy of the areas (out/<area>/copies.py) over TREE: the copy's
OLD text replaced by NEW in a tree of a worker's own, its fixtures' LIST lines run, CAUGHT where one of them is no longer clang's.

A worker's tree is a copy of TREE without .git; its home is a copy of the warm home TREE.home; what a copy's run writes in it
is taken out after it, and a copy that no line catches is asked again over an empty home (a summary kept before hides a fault of
the reader). Each result goes to end/copies.log as a line `CAUGHT|MISSED|BAD area id fixture what', so a run goes on where the
last one stopped (-f: from the start)."""
import sys, os, re, shutil, time, threading, subprocess
sys.path.insert(0, "/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m")
import pr, lists
from concurrent.futures import ThreadPoolExecutor
M = pr.S; LOG = os.environ.get('RC_LOG', M + '/end/copies.log')
def load(areas):
    import json
    return [tuple(c) for c in json.load(open(os.environ.get('RC_JSON', M + '/copies.json'))) if not areas or c[0] in areas]
def main():
    A = sys.argv[1:]; T = os.path.abspath(A.pop(0)); areas = None; only = None; part = None; J = 4; fresh = False; most = 0; t1 = time.time()
    while A:
        x = A.pop(0)
        if x == '-a': areas = A.pop(0).split(',')
        elif x == '-o': only = A.pop(0).split(',')
        elif x == '-j': J = int(A.pop(0))
        elif x == '-f': fresh = True
        elif x == '-k': part = tuple(map(int, A.pop(0).split('/')))   # the K-th of N parts
        elif x == '-m': most = int(A.pop(0))   # seconds, after which no further copy begins
    C = load(areas); L = lists.lines(T); by = {}; every = {}; C = C[part[0] - 1::part[1]] if part else C
    for it in L:
        if it[2]: by.setdefault((it[0], os.path.basename(it[2][2])), []).append(it); every.setdefault(os.path.basename(it[2][2]), []).append(it)
    done = set()
    if os.path.isfile(LOG) and not fresh:
        for l in open(LOG):
            q = l.split(None, 3)
            if len(q) >= 3 and ( q[0] == 'CAUGHT' or most ): done.add((q[1], q[2]))
    todo = [c for c in C if (c[0], c[1]) not in done and (not only or c[1] in only)]
    print('%d copies, %d to run' % (len(C), len(todo))); sys.stdout.flush(); lock = threading.Lock(); free = []; left = []
    for i in range(J):
        w = '%s/end/w%d' % (M, i); shutil.rmtree(w, ignore_errors=True); shutil.rmtree(w + '.home', ignore_errors=True)
        subprocess.check_call('mkdir -p %s && cd %s && tar cf - --exclude=.git --exclude=KB . | tar xf - -C %s && { [ -d %s.home ] && cp -a %s.home %s.home || mkdir -p %s.home; }' % (w, T, w, T, T, w, w), shell=True)
        free.append(w)
    ref = {}   # what the unbroken tree says of a fixture with no line of a LIST
    def plain(t, f):   # the words of a build, and the built program's output where the fixture is one that runs
        import tempfile
        d, b = os.path.split(f); p = d + '/' + os.path.splitext(b)[0]; cpp = b.endswith('.cpp'); e = pr.env(t); fl = []
        if os.path.exists(p + '.std'): fl = ['-std=' + open(p + '.std').read().strip().replace('-std=', '')]
        if os.path.exists(p + '.flags'): fl = open(p + '.flags').read().split()
        td = tempfile.mkdtemp(prefix='rc', dir=pr.S + '/tmp'); go = '/run/' in f or '/alone/' in f
        try:
            c = [t + '/bin/cicilang++'] if cpp else [t + '/bin/cicilang', '--no-kb']
            s, o = pr.run(c + fl + ([b, '-lm', '-lpthread', '-o', td + '/x'] if go else ['-c', b, '-o', td + '/x.o']), d, e, 400 if cpp else 120); r = [s] + o.replace(t, 'T').split('\n')
            if go and s == 0: s, o = pr.run([td + '/x'], d, e, 60); r += [s] + o.replace(td, 'D').split('\n')
            return r
        finally: shutil.rmtree(td, ignore_errors=True)
    def other(w, f):   # does the broken copy say another thing than the tree does?
        if not os.path.isfile(T + '/' + f): return None
        with lock: r = ref.get(f)
        if r is None:
            r = plain(T, T + '/' + f)
            with lock: ref[f] = r
        return plain(w, w + '/' + f) != r
    def say(k, c, fx, why):
        with lock:
            l = '%s %s %s %s | %s' % (k, c[0], c[1], fx, why); print(l); sys.stdout.flush(); open(LOG, 'a').write(l + '\n')
    def one(c):
        a, i, f, old, new, fxs, what = c
        if most and time.time() - t1 > most: left.append(c); return
        with lock: w = free.pop()
        p = w + '/' + f; s = None
        try:
            s = open(p, encoding='utf-8').read()
            if s.count(old) != 1: say('BAD', c, '-', 'OLD stands %d times' % s.count(old)); return
            open(p, 'w', encoding='utf-8').write(s.replace(old, new)); its = []
            for x in fxs:
                k = by.get((a, os.path.basename(x))) if '/' not in x else [y for y in L if y[2] and os.path.abspath(y[2][2]).endswith('/' + x)]   # a path's own lines, in any area's list, by their mode
                k = k or ( every.get(os.path.basename(x)) if '/' not in x else None ); its += k if k else [x if '/' in x else 'test/c/group196/%s/%s' % (a, x)]
            its = [q for q in its if not isinstance(q, str) or os.path.isfile(T + '/' + q)]
            if not its: say('BAD', c, ','.join(fxs), 'no such fixture'); return
            for again in (False, True):
                if again: shutil.rmtree(w + '.home'); os.makedirs(w + '.home')
                t0 = time.time() - 1
                for it in its:
                    if isinstance(it, str):
                        if other(w, it): say('CAUGHT', c, os.path.basename(it), what[:90]); return
                        continue
                    q = it[2]; q = (q[0], q[1], q[2].replace(T, w), q[3]); _, x, y = lists.run(w, (it[0], it[1], q))
                    if x is not None or (x is None and y is not None):
                        say('CAUGHT', c, os.path.basename(q[2]), what[:90]); return
                if not again and not any(re.search(r'ccl_(syntax|include|pp|cpp|xid|infer|ir|check|driver)', f) for _ in (0,)): break
            pre = {re.sub(r'\d*$', '', os.path.splitext(os.path.basename(x))[0]) for x in fxs}; top = {y[1].split('|')[0] for y in its if not isinstance(y, str)}   # ... and by the other lines of its topic and of its fixtures' names: one that catches it is the copy's fixture
            had = {id(y) for y in its}; more = [y for y in L if y[2] and id(y) not in had and (y[0] == a and y[1].split('|')[0] in top and y[1].split('|')[0] != 'mended' or re.sub(r'\d*$', '', os.path.splitext(os.path.basename(y[2][2]))[0]) in pre)][:40]
            for it in more:
                q = it[2]; q = (q[0], q[1], q[2].replace(T, w), q[3]); _, x, y = lists.run(w, (it[0], it[1], q))
                if x is not None or (x is None and y is not None): say('CAUGHT', c, os.path.relpath(it[2][2], T), 'FOUND ' + what[:80]); return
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
    if left: print('LEFT %d' % len(left))
    r = [l.split(None, 1)[0] for l in open(LOG)] if os.path.isfile(LOG) else []
    print({k: r.count(k) for k in ('CAUGHT', 'MISSED', 'BAD')})
if __name__ == '__main__': main()
