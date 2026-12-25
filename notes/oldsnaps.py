# lists (or with -d removes) the areas' old snapshots under scratch/: a copy of the compiler's tree, or such a tree's home, that nothing touched for HOURS, that no process uses and that no agent's transcript named lately
import os, sys, time, glob, subprocess, re, shutil
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; H=float(sys.argv[1]); D='-d' in sys.argv
J='/root/.claude/projects/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/subagents/workflows/wf_73680ff1-9bb'
use=set()
for p in os.listdir('/proc'):
    if p.isdigit():
        for f in ('cwd',):
            try: use.add(os.readlink('/proc/%s/%s'%(p,f)))
            except OSError: pass
        try: use.add(open('/proc/%s/cmdline'%p).read().replace('\0',' '))
        except OSError: pass
U='\n'.join(use); tail={}
for t in glob.glob(J+'/agent-*.jsonl'):
    if time.time()-os.path.getmtime(t)<7200:
        with open(t,'rb') as f: f.seek(max(0,os.path.getsize(t)-1500000)); tail[t]=f.read().decode('utf-8','replace')
W='\n'.join(tail.values()); n=0; tot=0
for a in sorted(os.listdir(M+'/scratch')):
    for x in sorted(os.listdir(M+'/scratch/'+a)) if os.path.isdir(M+'/scratch/'+a) else []:
        d='%s/scratch/%s/%s'%(M,a,x)
        if os.path.islink(d) or not os.path.isdir(d): continue
        base=re.sub(r'\.home$','',d); tree=os.path.isfile(base+'/library/ccl_cpp.pl') or (d.endswith('.home') and os.path.isdir(d+'/.cicilang'))
        if not tree: continue
        new=0
        for r,ds,fs in os.walk(d):
            if r.count('/')-d.count('/')>4: ds[:]=[]; continue
            for f in fs+['.']:
                try: new=max(new,os.lstat(os.path.join(r,f)).st_ctime)
                except OSError: pass
        if time.time()-new<H*3600 or base in U: continue
        if re.search(re.escape('%s/%s'%(a,os.path.basename(base)))+r'\b',W): print('named',a,x); continue
        s=int(subprocess.run(['du','-sm',d],capture_output=True,text=True).stdout.split()[0]); tot+=s; n+=1; print('%5d MB %s/%s %s'%(s,a,x,time.strftime('%d-%H:%M',time.gmtime(new))))
        if D: shutil.rmtree(d,ignore_errors=True)
print(n,'directories,',tot,'MB','removed' if D else '')
