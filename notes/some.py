# some.py TREE FILE_WITH_DIFF_LINES|- : ask those lines (DIFF A topic|mode|file|flags) again
import sys,os,difflib; M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; sys.path.insert(0,M)
import lists,pr
from concurrent.futures import ThreadPoolExecutor
tree=os.path.abspath(sys.argv[1]); w=set()
for l in open(sys.argv[2]):
    if l.startswith('DIFF '): p=l.rstrip('\n').split(' ',2); w.add((p[1],p[2]))
L=[x for x in lists.lines(tree) if (x[0],x[1]) in w]; bad=0
with ThreadPoolExecutor(pr.N) as ex:
    for it,a,m in ex.map(lambda x: lists.run1(tree,x),L):
        if a is None: continue
        bad+=1; print('DIFF',it[0],it[1])
        for d in list(difflib.unified_diff(a,m,lineterm='',n=0))[2:][:14]: print('   ',d[:240])
        sys.stdout.flush()
print('%d of %d not ok'%(bad,len(L)))
