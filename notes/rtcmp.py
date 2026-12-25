import sys
def rd(p):
    r={}
    for l in open(p):
        f=l.split()
        if len(f)==6 and f[0].replace('.','').isdigit(): r[f[5]]=(float(f[0])+float(f[2]),int(f[4]))
    return r
a=rd(sys.argv[1]); b=rd(sys.argv[2]); n=int(sys.argv[3]); k=float(sys.argv[4]) if len(sys.argv)>4 else 2
print(sum(v[1] for v in a.values()),sum(v[1] for v in b.values()), '%.1f %.1f s'%(sum(v[0] for v in a.values())/1e6,sum(v[0] for v in b.values())/1e6))
print('by steps'); d=sorted(((b[q][1]-k*a.get(q,(0,0))[1],q) for q in b),reverse=True)
for x,q in d[:n]: print('  %d'%x,a.get(q,(0,0)),b[q],q)
print('by time'); d=sorted(((b[q][0]-k*a.get(q,(0,0))[0],q) for q in b),reverse=True)
for x,q in d[:n]: print('  %.0f ms'%(x/1000),a.get(q,(0,0)),b[q],q)
