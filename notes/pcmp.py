# pcmp.py OLD NEW [N]: two whole-run profiles, the predicates whose self time grew most
import sys,re
def rd(p):
    d={}
    for l in open(p,errors='replace'):
        m=re.match(r'\s*([\d.]+)\s+[\d.]+\s+([\d.]+)\s+[\d.]+\s+(\d+)\s+(\S.*)$',l)
        if m: d[m[4].strip()]=(float(m[1])+float(m[2]),int(m[3]))
    return d
a,b=rd(sys.argv[1]),rd(sys.argv[2]); n=int(sys.argv[3]) if len(sys.argv)>3 else 30
print('sums %.0f %.0f ms'%(sum(v[0] for v in a.values())/1e3,sum(v[0] for v in b.values())/1e3))
for k in sorted(b,key=lambda k:-(b[k][0]-a.get(k,(0,0))[0]))[:n]: print('%8.0f ms %+8.0f  steps %9d was %9d  %s'%(b[k][0]/1e3,(b[k][0]-a.get(k,(0,0))[0])/1e3,b[k][1],a.get(k,(0,0))[1],k))
