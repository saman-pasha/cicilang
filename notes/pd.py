# pd.py TREEA TREEB REGEX [W]: the lines of the clauses whose first line matches REGEX that are in one library and not in the other
import sys,re,glob,os
B='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/'
def tr(t): return B+('mine' if t=='mine' else 'bis/'+t)
def lines(t,rx):
    r=[]
    for f in sorted(glob.glob(tr(t)+'/library/*.pl')):
        on=False
        for l in open(f,encoding='utf-8'):
            if l[:1] not in ' \t%\n': on=re.match(rx,l) is not None
            if on and l.strip() and l[0]!='%': r.append(l.rstrip('\n'))
    return r
a=lines(sys.argv[1],sys.argv[3]); b=lines(sys.argv[2],sys.argv[3]); W=int(sys.argv[4]) if len(sys.argv)>4 else 700
import difflib
for l in difflib.ndiff(a,b):
    if l[0] in '+-': print(l[:W])
