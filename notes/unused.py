"""unused.py TREE: predicates that nothing in the library, bin or module names but their own heads"""
import sys,re,glob,collections
T=sys.argv[1]; txt=''; heads=collections.Counter(); 
for p in glob.glob(T+'/library/*.pl')+[T+'/bin/cicilang',T+'/module/cicilang.cicili']+glob.glob(T+'/test/*.pl')+glob.glob(T+'/test/*.sh'):
    t=open(p,encoding='utf-8',errors='replace').read()
    if p.endswith('.pl'):
        t='\n'.join(l if not l.startswith('%') else '' for l in t.split('\n')); t=re.sub(r'(?m)\.\s+%.*$','.',t)
        for m in re.finditer(r'(?m)^([a-z]\w*)(?=\(| :-| -->|\.)',t): heads[m.group(1)]+=1
    txt+=t+'\n'
c=collections.Counter(re.findall(r"[a-z]\w*",txt))
for h in sorted(heads):
    if c[h]<=heads[h] and re.match(r'(ccl|pp|cpp|ck|ir|dr|wx|san)_',h): print(h,heads[h])
