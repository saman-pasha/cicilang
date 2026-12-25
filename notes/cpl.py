import sys
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'
ns={}; exec(open(M+'/out/G/copies.py').read(),ns)
w=sys.argv[1].split(',')
for c in ns['COPIES']:
    if c[0] in w: print('==',c[0],c[1],c[4],c[5]); print('  O',c[2][:700]); print('  N',c[3][:700])
