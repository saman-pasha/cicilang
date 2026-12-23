import sys,os,shutil,subprocess
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; T=M+'/wt/A'
r={}; exec(open(M+'/out/A/copies.py').read(),r); ck=sys.argv[1]
for c in r['COPIES']:
    if c[0] in sys.argv[2:]:
        d=M+'/scratch/A/cp/k'+c[0]; shutil.rmtree(d,ignore_errors=True); os.makedirs(d)
        for x in os.listdir(T):
            if x not in ('library','.git'): os.symlink(T+'/'+x,d+'/'+x)
        shutil.copytree(T+'/library',d+'/library'); s=open(d+'/'+c[1]).read(); assert s.count(c[2])==1,c[0]
        open(d+'/'+c[1],'w').write(s.replace(c[2],c[3]))
        o=subprocess.run(['sh',M+'/scratch/A/rk.sh',ck],env=dict(os.environ,TREE=d),stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.STDOUT).stdout.decode('latin1')
        print(c[0],o[:60].replace('\n',' ')); shutil.rmtree(d,ignore_errors=True); shutil.rmtree(d+'.home',ignore_errors=True)
