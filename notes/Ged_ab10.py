exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_ir.pl'
r(p,"ccl_members_of(CT, Ms), length(Ms, K), I1 < K -> append(Pre, [I1], NP)","ccl_members_of(CT, Ms), ccl_init_at(Ms, I1, I2), length(Ms, K), I2 < K -> append(Pre, [I2], NP)   % past an unnamed bit-field (1.6.196)")
r(p,"\\+ ir_io_whole(V, TT) -> append(P, [0], P1), ir_io_descend(T, P1, V, NP) ; NP = P ).","\\+ ir_io_whole(V, TT) -> ( TT = base(_, [struct(_, _)]), ccl_members_of(TT, Ms) -> ccl_init_at(Ms, 0, I) ; I = 0 ), append(P, [I], P1), ir_io_descend(T, P1, V, NP) ; NP = P ).")
