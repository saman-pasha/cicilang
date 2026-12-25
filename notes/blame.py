# blame.py GOOD BAD FILE [FLAGS...] : the smallest set of changed lines of BAD's library over GOOD's that keeps BAD's words of FILE
import sys,os,subprocess,difflib,shutil,re
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'
good,bad,f=sys.argv[1:4]; fl=sys.argv[4:]; f=os.path.abspath(f); name=os.path.basename(f)
w='%s/end/bl/%s.%d'%(M,name,os.getpid()); shutil.rmtree(w,ignore_errors=True); os.makedirs(w+'/library'); 
for d in ('bin','module'): shutil.copytree(bad+'/'+d,w+'/'+d,symlinks=True,ignore=shutil.ignore_patterns('*.o'))
L=sorted(x for x in os.listdir(bad+'/library')); G={};H=[]
rd=lambda p: open(p,encoding='utf-8').read().split('\n')
for x in L:
    p=bad+'/library/'+x
    if not x.endswith('.pl') or os.path.isdir(p): os.symlink(p,w+'/library/'+x); continue
    if not os.path.isfile(good+'/library/'+x): shutil.copy(p,w+'/library/'+x); continue
    a=rd(good+'/library/'+x); b=rd(p)
    if a==b: os.symlink(p,w+'/library/'+x); continue
    G[x]=a
    for t,i1,i2,j1,j2 in difflib.SequenceMatcher(None,a,b,autojunk=False).get_opcodes() :
        if t=='equal': continue
        # a line changed for a line, each alone
        if i2-i1==j2-j1:
            for k in range(i2-i1): H.append((x,i1+k,i1+k+1,b[j1+k:j1+k+1]))
        elif i1==i2: H+=[(x,i1,i2,[l]) for l in b[j1:j2]]
        else: H.append((x,i1,i2,b[j1:j2]))
def write(S):
    for x in G:
        o=[];p=0
        for (_,i1,i2,r) in sorted((h for h in S if h[0]==x),key=lambda h:(h[1],h[2])): o+=G[x][p:i1]+r; p=i2
        o+=G[x][p:]; open(w+'/library/'+x,'w',encoding='utf-8').write('\n'.join(o))
P='/root/Projects/GitHub'; e=dict(os.environ); e.update(CICILI=P+'/cicili',COCOLOG=P+'/cocolog',ZIGURATIP=P+'/ZiguratIP',ZIGURATIP_HOME=P+'/ZiguratIP/home',LD_LIBRARY_PATH=P+'/ZiguratIP/home/lib',LLVM='/usr/lib/llvm-23',CICILANG_NO_IR_CACHE='1',HOME=os.environ.get('BLHOME',bad+'.home')); e.pop('COCOLOG_LIBRARY',None)
RUN=os.environ.get('BLRUN'); SY=['-o',w+'/x.out'] if RUN else ['-fsyntax-only']
run1=lambda: subprocess.run(['bash','-c','ulimit -t 60; ulimit -v 2800000; exec "$@"','x',w+'/bin/'+('cicilang' if f.endswith('.c') else 'cicilang++')]+(['--no-kb'] if f.endswith('.c') else [])+SY+fl+[name],cwd=os.path.dirname(f),env=e,capture_output=True,text=True,errors='replace')
n=0
def out(S):
    global n; n+=1; write(S); q=w+'/x.out'
    if os.path.exists(q): os.unlink(q)
    r=run1(); o=r.stdout+r.stderr
    if RUN and os.path.exists(q):
        try: r=subprocess.run([q],cwd=os.path.dirname(f),env=e,capture_output=True,text=True,errors='replace',timeout=20,stdin=subprocess.DEVNULL); o+='exit %d\n'%r.returncode+r.stdout
        except Exception as x: o+='stop'
    return o
B=out(H); A=out([])
print(name,'changes',len(H)); 
if A==B and not os.environ.get('BLTIME'): print('  the same words over both trees'); sys.exit()
for l in list(difflib.unified_diff(A.split('\n'),B.split('\n'),lineterm='',n=0))[2:][:8]: print('   ',l[:200])
isbad=lambda S: out(S)==B
if os.environ.get('BLTIME'):   # bad: a run past BLTIME processor seconds whose words are none of a broken library
    LIM=int(os.environ['BLTIME'])
    def isbad(S):
        global n; n+=1; write(S); r=subprocess.run(['bash','-c','ulimit -t %d; ulimit -v 2800000; exec "$@"'%LIM,'x',w+'/bin/'+('cicilang' if f.endswith('.c') else 'cicilang++')]+(['--no-kb'] if f.endswith('.c') else [])+SY+fl+[name],cwd=os.path.dirname(f),env=e,capture_output=True,text=True,errors='replace'); return r.returncode in (137,-9,152,-24) or 'Killed' in r.stderr or 'CPU' in r.stderr
if os.environ.get('BLWORD'): W=os.environ['BLWORD']; isbad=lambda S: ((W in out(S)) == (W in B))
c=2
while len(H)>1 and n<int(os.environ.get('BLN',260)):
    k=max(1,len(H)//c); done=False; i=0
    while i<len(H):
        T=H[:i]+H[i+k:]
        if T and isbad(T): H=T; done=True
        else: i+=k
        if n>=int(os.environ.get('BLN',260)): break
    if k==1 and not done: break
    c=max(2,min(len(H),c if done else c*2)) if k>1 or done else c
print('  runs',n,'left',len(H))
for h in H:
    o=G[h[0]][h[1]:h[2]]; print('  @',h[0],h[1]+1)
    for l in o[:9]: print('    -',l[:500])
    for l in h[3][:9]: print('    +',l[:500])
shutil.rmtree(w,ignore_errors=True)
