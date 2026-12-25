# auto.py DIFFFILE OUTDIR [N] : for each DIFF line, the merge after which it was wrong, then blame.py over that pair; OUTDIR/<file>.txt
import sys,os,subprocess; M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; sys.path.insert(0,M)
import lists,pr
from concurrent.futures import ThreadPoolExecutor
O=sys.argv[2]; os.makedirs(O,exist_ok=True); NP=int(sys.argv[3]) if len(sys.argv)>3 else 3; w=set()
for l in open(sys.argv[1]):
    if l.startswith('DIFF '): p=l.rstrip('\n').split(' ',2); w.add((p[1],p[2]))
L=[x for x in lists.lines(M+'/end/mine') if (x[0],x[1]) in w]
path=lambda t: M+'/end/blsnap' if t=='mine' else M+'/end/bis/'+t
ch={'A':['Ah','A','C','D','F','mine'],'C':['Ch','C','D','F','mine'],'D':['Dh','D','F','mine'],'F':['Fh','F','mine'],'J':['Jh','mine'],'B':['Bh','mine']}
def one(x):
    f=x[2][2]; o='%s/%s.txt'%(O,os.path.basename(f)); T=ch.get(x[0],['A','C','D','F','mine']); r=[]; prev=None
    def ok(t):
        try: return lists.run1(path(t),x)[1] is None
        except Exception: return False
    if ok('mine'): open(o,'w').write('right over mine\n'); return
    s=[]; pair=None
    for t in T[:-1]:
        g=ok(t); s.append(t+('+' if g else '-'))
        if g: pair=t
    if pair is None: open(o,'w').write(' '.join(s)+' : right over none\n'); return
    nx=T[T.index(pair)+1]; e=dict(os.environ)
    if x[2][1]=='r': e['BLRUN']='1'
    try: q=subprocess.run(['python3',M+'/end/blame.py',path(pair),path(nx),f]+x[2][3],env=e,capture_output=True,text=True,timeout=2400); t=q.stdout+q.stderr[-600:]
    except subprocess.TimeoutExpired as z: t='time\n'+(z.stdout or b'').decode()
    open(o,'w').write(' '.join(s)+' : %s -> %s\n'%(pair,nx)+t)
with ThreadPoolExecutor(NP) as ex: list(ex.map(one,L))
print('all done')
