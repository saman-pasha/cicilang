# bis.py DIFFFILE [TREES] : each DIFF line over the snapshots of the merges; a column a tree, + right, - wrong
import sys,os; M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; sys.path.insert(0,M)
import lists,pr
from concurrent.futures import ThreadPoolExecutor
me=M+'/end/mine'; ts=(sys.argv[2] if len(sys.argv)>2 else 'A,C,D,F,J').split(','); w=set()
for l in open(sys.argv[1]):
    if l.startswith('DIFF '): p=l.rstrip('\n').split(' ',2); w.add((p[1],p[2]))
L=[x for x in lists.lines(me) if (x[0],x[1]) in w]
jobs=[(x,t) for x in L for t in ts]
def one(j):
    x,t=j
    try: it,a,m=lists.run1(M+'/end/bis/'+t,x)
    except Exception as e: return (x,t,'!')
    return (x,t,'+' if a is None else ('E' if any('existence_error' in s for s in m) else '-'))
R={}
with ThreadPoolExecutor(pr.N) as ex:
    for x,t,r in ex.map(one,jobs): R[(x[0],x[1],t)]=r
for x in L: print(x[0],x[1],' '.join(t+R[(x[0],x[1],t)] for t in ts)); sys.stdout.flush()
