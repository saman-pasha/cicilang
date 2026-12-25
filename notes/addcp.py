# addcp.py : reads tuples (id, file, old, new, [fixtures], what) from stdin, checks each OLD in mine, and puts them into out/M/copies.py
import sys
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; p=M+'/out/M/copies.py'; s=open(p,encoding='utf-8').read().rstrip(); N=eval(sys.stdin.read()); assert s.endswith(']')
for i,f,o,n,x,w in N:
    t=open(M+'/end/mine/'+f,encoding='utf-8').read(); assert t.count(o)==1,(i,t.count(o)); s=s[:-1].rstrip()+"\n (%r, %r, %r, %r, %r, %r),\n]"%(i,f,o,n,x,w)
open(p,'w',encoding='utf-8').write(s+'\n'); print(len(N),'copies')
