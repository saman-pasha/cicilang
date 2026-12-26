# bis.py FILE.pl 'HEAD' 'GOAL true or false' PROBE.cpp : the clause's goals, each preceded by a line that says whether GOAL holds
import sys,re,subprocess
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'
p=M+'/end/mine/library/'+sys.argv[1]; o=open(p).read(); s=o; h=sys.argv[2]; d=M+'/scratch/me/d.txt'
open(d,'w').close()
i=s.index('\n'+h)+1; j=re.compile(r'\.(\s+%[^\n]*)?\n(?=\S)').search(s,i).end()
b=s[i:j]; n=[0]
def f(m): n[0]+=1; return ",\n    zz_t(%d), "%n[0]
b=re.sub(r',(?:[ \t]*%[^\n]*)?\n(?:    %%[^\n]*\n)*    (?=[(a-z\\])(?!->)(?!;)',f,b)
s=s[:i]+b+s[j:]+"\nzz_t(W) :- open('"+d+"', append, Z), ( catch(("+sys.argv[3]+"), _, fail) -> K = yes ; K = no ), writeq(Z, W-K), nl(Z), close(Z).\n"
try:
    open(p,'w').write(s); subprocess.run(['sh',M+'/end/qm.sh',sys.argv[4],'--','-std=c++20'],capture_output=True)
finally: open(p,'w').write(o)
print(b.count('zz_t'), open(d).read().replace('\n',' ')[:700])
L=b.split('\n'); 
for l in L:
    m=re.match(r'    zz_t\((\d+)\), (.{0,110})',l)
    if m: print(m.group(1),m.group(2))
