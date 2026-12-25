# two.py TREE LINE... : lines `AREA|FILE' of the lists, each by its own LIST line
import sys,os
sys.path.insert(0,'/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'); import lists,difflib
from concurrent.futures import ThreadPoolExecutor
T=os.path.abspath(sys.argv[1]); w=set(sys.argv[2:]); L=[l for l in lists.lines(T) if l[2] and os.path.basename(l[2][2]) in w]
with ThreadPoolExecutor(4) as ex:
    for it,a,m in ex.map(lambda x: lists.run1(T,x),L):
        print('SAME' if a is None else 'DIFF',it[1][:100])
        if a is not None:
            for d in list(difflib.unified_diff(a,m,lineterm='',n=0))[2:][:10]: print('   ',d[:200])
