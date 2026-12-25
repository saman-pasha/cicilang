"""variables that both sides of a merge gave one clause: clash.py TREE BASE TRUNK THEIRS [FILE-GLOB]"""
import sys,re,subprocess,difflib,collections
T,B,O,G=sys.argv[1:5]
def show(rev,f):
    p=subprocess.run(['git','-C',T,'show','%s:%s'%(rev,f)],capture_output=True); return p.stdout.decode('utf-8','replace')
def clauses(t):
    r=[];c=[]
    for l in t.split('\n'):
        if not c and (l.startswith('%') or not l.strip()): continue
        c.append(l); s=re.sub(r"\s+%.*$",'',l) if not l.strip().startswith('%') else ''
        if s.rstrip().endswith('.'): r.append('\n'.join(c)); c=[]
        elif len(c)>400: r.append('\n'.join(c)); c=[]
    return r
def head(c): m=re.match(r"'[^']*'|[a-z:][\w$]*",c); return m.group(0) if m else ''
def code(c): return '\n'.join(re.sub(r'\s%.*$','',l) for l in c.split('\n') if not l.strip().startswith('%'))
def vs(c): return set(re.findall(r"(?<![\w'$])[A-Z]\w*",re.sub(r"'(?:[^'\\]|\\.|'')*'","''",code(c))))
fs=[f for f in subprocess.run(['git','-C',T,'ls-files','library/*.pl'],capture_output=True,text=True).stdout.split() if '/ccllib/' not in f]
for f in fs:
    cur=open(T+'/'+f,encoding='utf-8',errors='replace').read(); b,o,g=show(B,f),show(O,f),show(G,f)
    if not g or not b: continue
    so,sg=set(clauses(o)),set(clauses(g))
    by=collections.defaultdict(list); bo=collections.defaultdict(list); bg=collections.defaultdict(list)
    for c in clauses(b): by[head(c)].append(c)
    for c in so: bo[head(c)].append(c)
    for c in sg: bg[head(c)].append(c)
    for c in clauses(cur):
        if c in so or c in sg: continue
        h=head(c)
        def best(L): 
            m=max(L,key=lambda x:difflib.SequenceMatcher(None,x[:1500],c[:1500],autojunk=False).quick_ratio(),default=None); return m
        x,y,z=best(by[h]),best(bo[h]),best(bg[h])
        if not (x and y and z): print('NEW ',f,c[:90].replace('\n',' ')); continue
        both=(((vs(y)-vs(x))&vs(z))|((vs(z)-vs(x))&vs(y)))&vs(c)
        if both: print('CLASH',f,h,sorted(both)); print('    ',c[:160].replace('\n',' '))
