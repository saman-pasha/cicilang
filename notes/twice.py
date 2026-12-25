# twice.py TREE OUT [N]: each C program of the lists built twice over one store; the second's words are the first's, or its line
import sys,subprocess,os,re,glob,tempfile,shutil
from concurrent.futures import ThreadPoolExecutor
S='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad'; M=S+'/m'
t,out=sys.argv[1:3]; n=int(sys.argv[3]) if len(sys.argv)>3 else 2
env=dict(l.split('=',1) for l in subprocess.run(['bash','-c','. %s/env.sh %s; . %s/ci/exports.sh; env'%(M,t,S)],capture_output=True,text=True).stdout.split('\n') if '=' in l and not l.startswith(' '))
jobs={}
for L in glob.glob(t+'/test/c/group*/*/LIST'):
    for l in open(L):
        p=l.rstrip('\n').split('|')
        if l.startswith('#') or len(p)<4 or not p[2].endswith('.c') or ' ' in p[2]: continue
        jobs[(os.path.dirname(L),p[2],p[3])]=1
js=sorted(jobs); js=[j for k,j in enumerate(js) if k%3==1]; f=open(out,'w'); print(len(js),'jobs',file=f,flush=True)
def one(j,h):
    d,x,fl=j; e=dict(env); e['HOME']=h; r=[]
    for k in range(2):
        try: p=subprocess.run([t+'/bin/cicilang','-fsyntax-only']+fl.split()+[x],cwd=d,env=e,stdin=subprocess.DEVNULL,capture_output=True,text=True,timeout=120); r.append((p.returncode,p.stdout+p.stderr))
        except subprocess.TimeoutExpired: r.append(('T',''))
        except Exception as ex: r.append(('X',str(ex)))
    return r
hs=[tempfile.mkdtemp(dir=M+'/scratch/me') for _ in range(n)]
import queue; q=queue.Queue(); [q.put(h) for h in hs]
def run(j):
    h=q.get()
    try: return one(j,h)
    finally: q.put(h)
b=0
with ThreadPoolExecutor(n) as ex:
    for j,r in zip(js,ex.map(run,js)):
        if r[0]!=r[1]:
            b+=1; print('DIFF',j,r[0][0],r[1][0],file=f)
            import difflib
            for l in list(difflib.unified_diff(r[0][1].split('\n'),r[1][1].split('\n'),lineterm='',n=0))[2:9]: print('   ',l[:200],file=f)
            f.flush()
print(b,'differ',file=f); f.close(); [shutil.rmtree(h,True) for h in hs]
