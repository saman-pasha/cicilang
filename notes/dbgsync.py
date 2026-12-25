# dbgsync.py FILE 'OLD' 'NEW' ... : the debug tree's library from mine, dbgw/1 defined, each OLD (once at least) replaced by NEW
import shutil,glob,sys
S='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad'; M=S+'/m'; d=M+'/end/bis/dbg/library'
for f in glob.glob(M+'/end/mine/library/*.pl'): shutil.copy(f,d)
p=d+'/ccl_cpp_expr.pl'; s=open(p,encoding='utf-8').read()
s+="\ndbgw(T) :- open('%s/scratch/me/dbg.txt', append, S), write(S, T), nl(S), close(S).\n"%M
open(p,'w',encoding='utf-8').write(s)
a=sys.argv[1:]
while a:
    f,o,n=a[:3]; a=a[3:]; p=d+'/'+f; s=open(p,encoding='utf-8').read(); assert o in s,(f,o); s=s.replace(o,n); open(p,'w',encoding='utf-8').write(s)
