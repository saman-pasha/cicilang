"""unused2.py TREE: predicates named by their own clauses alone"""
import sys,re,glob,collections
T=sys.argv[1]; use=collections.defaultdict(set); defs=set()
for p in glob.glob(T+'/library/*.pl')+[T+'/bin/cicilang',T+'/module/cicilang.cicili']+glob.glob(T+'/test/*.pl')+glob.glob(T+'/test/*.sh'):
    cur='@'+p
    for l in open(p,encoding='utf-8',errors='replace'):
        if p.endswith('.pl'):
            if l.startswith('%'): continue
            m=re.match(r"([a-z]\w*)",l)
            if m: cur=m.group(1); defs.add(cur)
            l=re.sub(r'\s%.*$','',l)
        for w in set(re.findall(r'[a-z]\w*',l)): use[w].add(cur)
for d in sorted(defs):
    if use[d]<={d} and re.match(r'(ccl|pp|cpp|ck|ir|dr|wx|san)_',d): print(d)
