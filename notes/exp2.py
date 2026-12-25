#!/usr/bin/env python3
# exp.py TREE FILE... : a run fixture's output against its NAME.expect, under pr.py's slots and caps
import sys, os, tempfile, shutil, importlib.util
sys.argv, A = [sys.argv[0], '-h'], sys.argv[1:]
import io, contextlib
spec = importlib.util.spec_from_file_location('pr', '/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/pr.py'); pr = importlib.util.module_from_spec(spec)
with contextlib.redirect_stdout(io.StringIO()): spec.loader.exec_module(pr)
from concurrent.futures import ThreadPoolExecutor
tree = os.path.abspath(A[0])
def one(f):
    d, b = os.path.split(os.path.abspath(f)); n, x = os.path.splitext(b); cpp = x == '.cpp'; e = pr.env(tree); fl = []
    p = d + '/' + n
    if os.path.exists(p + '.std'): fl = ['-std=' + open(p + '.std').read().strip().replace('-std=', '')]
    if os.path.exists(p + '.flags'): fl = open(p + '.flags').read().split()
    t = tempfile.mkdtemp(prefix='ex', dir=pr.S + '/tmp'); c = [tree + '/bin/cicilang++'] if cpp else [tree + '/bin/cicilang', '--no-kb']
    s, w = pr.run(c + fl + [b, '-lm', '-lpthread', '-o', t + '/x'], d, e, 400 if cpp else 120)
    if s != 0: r = 'BUILD %s %s' % (s, ' / '.join(w.strip().split('\n')[-3:])[:300])
    else:
        inp = p + '.stdin'; s, o = pr.run(['sh', '-c', '"$0" "$@"' + (' < ' + inp if os.path.exists(inp) else '') + ' 2>&1', t + '/x'] + ([] if cpp else ['arg1', 'arg2']), d, e, 60); x = open(p + '.expect').read() if os.path.exists(p + '.expect') else None
        r = 'ok' if x is not None and (o.rstrip('\n') == x.rstrip('\n') or (o + 'exit %s' % s).rstrip('\n') == x.rstrip('\n')) else 'OUTPUT exit %s %r' % (s, o[-150:])
    shutil.rmtree(t, ignore_errors=True); return f, r
n = 0
with ThreadPoolExecutor(4) as ex:
    for f, r in ex.map(one, A[1:]):
        if r != 'ok': print(f, r); n += 1
print('%d of %d not ok' % (n, len(A) - 1))
