#!/usr/bin/env python3
"""wm.py [-n]: every conflict of the merge in this checkout, merged by its words where both sides changed other words of a text; the rest is shown (its three sides, word by word)
and stays as a conflict. After it: both.py for what is left, git add."""
import re,sys,subprocess,tempfile,os
fs=subprocess.run(['git','diff','--name-only','--diff-filter=U'],capture_output=True,text=True).stdout.split()
R=re.compile(r'<<<<<<< [^\n]*\n(.*?)\|\|\|\|\|\|\| [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',re.S)
tk=lambda s:re.findall(r'\w+|\s+|[^\w\s]',s)
def m3(o,b,t):
    d=tempfile.mkdtemp(); ps=[]
    for n,s in (('o',o),('b',b),('t',t)):
        p=d+'/'+n; open(p,'w',encoding='utf-8').write('\n'.join(x.replace('\\','\\\\').replace('\n','\\n') for x in tk(s))+'\n'); ps.append(p)
    r=subprocess.run(['git','merge-file','-p']+ps,capture_output=True,text=True)
    if r.returncode!=0: return None
    return ''.join(x.replace('\\\\','\0').replace('\\n','\n').replace('\0','\\') for x in r.stdout[:-1].split('\n'))
left=0; ok=0
for f in fs:
    if not os.path.isfile(f): print('no file',f); continue
    if '-n' not in sys.argv: subprocess.run(['git','checkout','--conflict=diff3','--',f],capture_output=True)
    t=open(f,encoding='utf-8').read(); k=[0]
    def g(m):
        global left,ok
        o,b,th=m.groups(); k[0]+=1
        if o==th: ok+=1; return o
        if o==b: ok+=1; return th
        if th==b: ok+=1; return o
        r=m3(o,b,th)
        if r is not None: ok+=1; print('BY WORDS %s #%d: %s'%(f,k[0],r.strip()[:110].replace('\n',' / '))); return r
        left+=1; print('\n=== LEFT %s #%d\n--- ours\n%s--- base\n%s--- theirs\n%s'%(f,k[0],o,b,th)); return '<<<<<<< ours\n'+o+'=======\n'+th+'>>>>>>> theirs\n'
    t=R.sub(g,t); open(f,'w',encoding='utf-8').write(t)
print(ok,'merged by the tool,',left,'left')
