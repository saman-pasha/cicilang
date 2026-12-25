"""gl.py TREE AREA TOPIC[,TOPIC...]: the LIST lines of those topics alone, by lists.py's own run; what differs"""
import sys; sys.path.insert(0,'/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m')
import lists, inspect
from concurrent.futures import ThreadPoolExecutor
T,A,P=sys.argv[1:4]; P=P.split(','); L=[x for x in lists.lines(T,[A]) if x[2] and (x[2][0] in P or P==['all'])]
bad=0
with ThreadPoolExecutor(3) as ex:
    for r in ex.map(lambda it: lists.run(T,it),L):
        it,d,_=r
        if d: bad+=1; print('DIFF',it[1]); [print('   ',x[:260]) for x in d[:int(sys.argv[4]) if len(sys.argv)>4 else 14]]
print(bad,'of',len(L),'not ok')
