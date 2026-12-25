"""split.py TREE: a predicate whose clauses stand in two places of a file, or in two files"""
import sys,re,glob,os
sys.argv=[sys.argv[0]]+sys.argv[1:]; T=sys.argv[1]
src=open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/undef.py').read()
ns={}; exec(src[:src.index('def arity')].replace('T = sys.argv[1]','T = None'),ns); strip=ns['strip']
def terms(t):
    # split at '.' followed by whitespace/end at depth any
    out=[];st=0;line=1
    for m in re.finditer(r'\.(?=\s|$)',t):
        if m.start()>0 and t[m.start()-1] in '+-*/\\^<>=~:?@#&.': continue
        s=t[st:m.start()]; k=len(s)-len(s.lstrip()); out.append((t.count('\n',0,st+k)+1,s.strip())); st=m.end()
    return out
seen={}; bad=0
for p in sorted(glob.glob(T+'/library/*.pl')):
    if os.path.basename(p) in ('ccl_uninames.pl','ccl_xid.pl','ccl_attrs.pl','ccl_cpumacros.pl','ccl_cpuflags.pl','ccl_cpus.pl','ccl_cpuexts.pl','ccl_predeforder.pl','ccl_libattrs.pl','ccl_bidrt.pl','ccl_wgroups.pl'): continue
    last=None; here={}
    for ln,s in terms(strip(open(p,encoding='utf-8').read())):
        m=re.match(r'([a-z]\w*)(\(?)',s)
        if not m: last=None; continue
        n=m.group(1); a=0
        i=m.end()
        if m.group(2):
            d=1;a=1
            while i<len(s) and d:
                c=s[i]
                if c in '([{': d+=1
                elif c in ')]}': d-=1
                elif c==',' and d==1: a+=1
                i+=1
        rest=s[i:].lstrip()
        if rest.startswith('-->') or re.match(r',\s*\[.*?\]\s*-->',rest): a+=2
        elif rest and not rest.startswith(':-'): last=None; continue
        k=(n,a)
        if k!=last and k in here: print('%s:%d %s/%d again (first %d)'%(os.path.basename(p),ln,n,a,here[k])); bad+=1
        if k not in here:
            here[k]=ln
            if k in seen: print('%s:%d %s/%d also in %s'%(os.path.basename(p),ln,n,a,seen[k])); bad+=1
            seen[k]='%s:%d'%(os.path.basename(p),ln)
        last=k
print(bad,'found')
