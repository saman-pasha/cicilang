#!/usr/bin/env python3
"""pr.py -- probes of single files against clang 23 (the owner's rule of 1.6.185: no gate, no net, files alone).

  python3 pr.py TREE [-r] [-q] [-o] [-c CLANG_ONLY_FLAG]... FILE... [-- FLAG...]

TREE     a cicilang checkout with library/*.so (its bin/cicilang and bin/cicilang++ are run)
FILE     .c by cicilang and clang, .cpp by cicilang++ and clang++ (-stdlib=libc++), each run in its own directory
-r       build and run too: compares the exit status and the output; without it -fsyntax-only's words are compared
-l       compare the code generation's words too (-c in place of -fsyntax-only)
-q       only the files that differ
-o       print both outputs in full
-k       keep the store on for C (default --no-kb)
FLAG     flags given to both compilers, -std=c23 and the like
Each run holds one of four slots of the box, 2.8 GB of address space and 120 s (-t N another), a home of the tree's own
(TREE.home), so any number of these may run at once. Words are compared as the driver gate's fmtf compares them: the
columns, the snippets and the include chains left out."""
import sys, os, re, subprocess, fcntl, time, tempfile, resource, shutil, difflib
from concurrent.futures import ThreadPoolExecutor
S = os.path.dirname(os.path.abspath(__file__))
SLOTS = os.environ.get('PR_SLOTS', S + '/slots'); N = int(os.environ.get('PR_N', 4))   # the stage's probes have two slots of their own
def slot():
    while True:
        for i in range(N):
            f = open('%s/%d' % (SLOTS, i), 'w')
            try: fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB); return f
            except OSError: f.close()
        time.sleep(0.05)
def env(tree):
    e = dict(os.environ); P = '/root/Projects/GitHub'
    e.update(CICILI=P + '/cicili', COCOLOG=os.environ.get('PR_COCOLOG', P + '/cocolog'), ZIGURATIP=P + '/ZiguratIP', ZIGURATIP_HOME=P + '/ZiguratIP/home',
             LD_LIBRARY_PATH=P + '/ZiguratIP/home/lib', LLVM=os.environ.get('PR_LLVM', '/usr/lib/llvm-23'), CL_SOURCE_REGISTRY=P + '/cicili/:', CICILANG_NO_IR_CACHE='1',
             PATH=P + '/.ci-bin:' + e['PATH'], HOME=tree.rstrip('/') + '.home')
    e.pop('COCOLOG_LIBRARY', None); os.makedirs(e['HOME'], exist_ok=True); return e
def lim(): resource.setrlimit(resource.RLIMIT_AS, (2800 << 20, 2800 << 20)); os.setsid()
def tree(pid):   # kills a run and what it started: a C++ build's processes for its headers have sessions of their own, and a kill of the group left them on the box for half an hour (24 December)
    r = {}
    for l in subprocess.run(['ps', '-eo', 'pid,ppid,args'], capture_output=True, text=True).stdout.split('\n')[1:]:
        f = l.split(None, 2)
        if len(f) == 3: r.setdefault(int(f[1]), []).append(int(f[0]))
        if len(f) == 3 and f[1] == '1' and 'ccl_drive_header(' in f[2] and 'cocolog' in f[2].split()[0]:   # one whose build is dead
            try: os.kill(int(f[0]), 9)
            except OSError: pass
    L = [pid]
    for q in L: L += r.get(q, [])
    for q in L:
        try: os.kill(q, 9)
        except OSError: pass
def cpu(pid):   # the processor seconds of a run and of all that it started
    r = {}; c = {}; hz = os.sysconf('SC_CLK_TCK')
    for q in os.listdir('/proc'):
        if not q.isdigit(): continue
        try: f = open('/proc/%s/stat' % q).read().rsplit(')', 1)[1].split()
        except (OSError, IndexError): continue
        r.setdefault(int(f[1]), []).append(int(q)); c[int(q)] = sum(map(int, f[11:15])) / hz
    L = [pid]
    for q in L: L += r.get(q, [])
    return sum(c.get(q, 0) for q in L)
def run(cmd, cwd, e, t, limited=True):
    f = slot()
    try:
        p = subprocess.Popen(cmd, cwd=cwd, env=e, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, preexec_fn=lim if limited else os.setsid)
        for i in range(6):   # t seconds of the run's own processor time, and six times t on the clock: under a load of 35 on four processors a build of 25 s took 120 s and its line said a difference that was none (24 December)
            try: o, _ = p.communicate(timeout=t); return p.returncode, o.decode('utf-8', 'replace')
            except subprocess.TimeoutExpired:
                if i == 5 or cpu(p.pid) >= t: break
        tree(p.pid); o, _ = p.communicate(); return 'TIMEOUT %ss' % t, o.decode('utf-8', 'replace')
    finally: f.close()
def words(o):
    r = []
    for l in o.split('\n'):
        if not re.search(r'warning:|error:|note:', l): continue
        l = re.sub(r'^(.*?):(\d+):\d+: ((fatal )?error|warning|note): ', r'\1:\2: \3: ', l)
        l = re.sub(r'^[^ ]*/([^/ ]*:\d+: )', r'\1', l); l = re.sub(r'^\./', '', l); l = re.sub(r'^cicilang(\+*): ', r'clang\1: ', l); r.append(l)
    return r
def one(tree, f, o):
    d, b = os.path.split(os.path.abspath(f)); cpp = b.endswith(('.cpp', '.cc', '.cxx', '.cppm')); e = env(tree)
    me = [tree + '/bin/cicilang++'] if cpp else [tree + '/bin/cicilang'] + ([] if o['k'] else ['--no-kb'])
    cl = ['clang++', '-stdlib=libc++', '-Wno-unused-command-line-argument'] if cpp else ['clang']
    mode = ['-c', '-o', '/dev/null'] if o['l'] else ['-fsyntax-only']
    cl = cl + o['c']
    if o['r']:
        t = tempfile.mkdtemp(prefix='pr', dir=S + '/tmp'); out = []
        for i, c in enumerate((cl, me)):
            x = '%s/%d' % (t, i); rp = ['-Wl,-rpath,/usr/lib/llvm-23/lib', '-L/usr/lib/llvm-23/lib', '-lc++abi'] if i == 0 and cpp else []
            s, w = run(c + o['f'] + [b, '-o', x] + rp, d, e, o['t'], i == 1)
            if s != 0: out.append(['build: %s' % s] + (words(w) or w.strip().split('\n')[-4:])); continue
            s2, w2 = run([x], d, e, 20); out.append(words(w) + ['exit %s' % s2] + w2.split('\n'))
        shutil.rmtree(t, ignore_errors=True); a, m = out
    else:
        sa, wa = run(cl + o['f'] + mode + [b], d, e, o['t'], False); sm, wm = run(me + o['f'] + mode + [b], d, e, o['t'])
        a, m = ['exit %d' % min(1, sa)] + words(wa), ['exit %s' % (sm if isinstance(sm, str) or sm > 1 else sm)] + words(wm)
        if sm not in (0,) and not words(wm): m += wm.strip().split('\n')[-3:]
    return f, a, m
def behind(tree):   # the main session's word where a tree holds many commits that the trunk has not: a late merge is a hard merge
    who = re.search(r'/(?:wt|scratch)/([A-K])(?:/|$)', tree)
    if not who: return
    w = S + '/tmp/word.' + who.group(1)   # a word of the main session to one area, said once
    try: t = open(w).read(); os.unlink(w); print('MAIN SESSION:', t.strip())
    except OSError: pass
    if not re.search(r'/wt/[A-K]$', tree): return
    try:
        g = S + '/trunk.git'; h = subprocess.run(['git', '-C', g, 'rev-parse', 'main'], timeout=20, capture_output=True, text=True).stdout.strip()
        n = int(subprocess.run(['git', '-C', tree, 'rev-list', '--count', '--no-merges', h + '..HEAD'], timeout=20, capture_output=True, text=True, env=dict(os.environ, GIT_ALTERNATE_OBJECT_DIRECTORIES=g + '/objects')).stdout or 0)
        if n >= 12: print('MAIN SESSION: this tree is %d commits ahead of the trunk. Finish the item in your hands, then sync.sh pull, probe and sync.sh push before you begin another one (other areas wait for your work, and only what is in the trunk goes to main, each hour). NEW: where the trunk moved while you probed, do not pull and probe again: sync.sh push merges by itself where there is no conflict, probes 48 lines and pushes; the main session probes whole lists over the merged tree.' % n)
    except Exception: pass
def main():
    A = sys.argv[1:]; o = dict(r=False, q=False, o=False, l=False, k=False, c=[], f=[], t=120); fs = []
    if not A or A[0] in ('-h', '--help'): print(__doc__); return
    tree = os.path.abspath(A.pop(0))
    while A:
        a = A.pop(0)
        if a == '--': o['f'] = A; break
        if a in ('-r', '-q', '-o', '-l', '-k'): o[a[1]] = True
        elif a == '-c': o['c'].append(A.pop(0))
        elif a == '-t': o['t'] = int(A.pop(0))
        else: fs.append(a)
    os.makedirs(S + '/tmp', exist_ok=True); bad = 0
    with ThreadPoolExecutor(N) as x:
        for f, a, m in x.map(lambda f: one(tree, f, o), fs):
            if a == m:
                if not o['q']: print('SAME %s' % f + ('' if not o['o'] else '\n    ' + '\n    '.join(a)))
                continue
            bad += 1; print('DIFF %s   (- clang 23, + cicilang)' % f)
            if o['o']: print('  clang:\n    ' + '\n    '.join(a) + '\n  cicilang:\n    ' + '\n    '.join(m))
            else: print('\n'.join('    ' + l for l in difflib.unified_diff(a, m, lineterm='', n=1) if not l.startswith(('---', '+++', '@@')))[:3000])
    print('%d of %d differ' % (bad, len(fs)))
    behind(tree)
if __name__ == '__main__': main()
