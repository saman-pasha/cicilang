from Ged import *
p='library/ccl_ir.pl'
m=list(C.finditer(rd(p))); assert len(m)==19,len(m)
o=[None]+[x.group(1) for x in m]; g=[None]+[x.group(2) for x in m]
def sub(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:100]); return s.replace(a,b)
new={}
# 1: enter, 2: leave
new[1]=sub(sub(o[1],"s(L0, C0, P, B, Q)","s(L0, C0, P, B, Q, O)"),"( nb_current('$ir_xnode', Q) -> true ; Q = none ),","( nb_current('$ir_xnode', Q) -> true ; Q = none ), ( nb_current('$ir_xown', O) -> true ; O = none ),")
a="( Kids = ['$paren'-_|_] -> B = p(B0) ; B = B0 ), nb_setval('$ir_xstack', [Kids, Top1|Rest])"
x=sub(o[2],a,"( Kids = ['$paren'-_|_] -> B = p(B0) ; B = B0 ), ( X = x(_, _), ( E = cast(_, _) ; E = index(_, _) ; E = bin(Op, _, _), memberchk(Op, ['+', '-']), catch(ccl_type_of(E, ET), _, fail), ET = ptr(_, _) ) -> nb_setval('$ir_xown', cast) ; nb_setval('$ir_xown', none) ), nb_setval('$ir_xstack', [Kids, Top1|Rest])")
x=sub(x,"ir_xleave(s(L0, C0, P, B, Q)) :-","ir_xleave(s(L0, C0, P, B, Q, O)) :-"); x=sub(x,"nb_setval('$ir_xnode', Q), nb_setval('$ir_line', L0)","nb_setval('$ir_xnode', Q), nb_setval('$ir_xown', O), nb_setval('$ir_line', L0)")
h=g[2][g[2].index("%% A CONVERSION THAT THE TEXT DOES NOT SPELL HAS ITS OPERAND'S FIRST TOKEN'S PLACE"):]
h=sub(h,"ir_xmade(V, s(_, _, yes, x(L, C), _)) :- atom(V), !,","ir_xmade(V, s(_, _, yes, B, _, _)) :- atom(V), ( B = x(L, C) -> true ; B = p(x(L, C)) ), !,")
new[2]=x+h
new[3]=sub(g[3],"I = init(Is) -> ( ir_xinit(Is, Pq, P2, Ks, []) -> true ; ir_xp(Pq, '{', Pb), ir_xskip(Pb, ['}'], 2000, P2), Ks = [] ), append(Ks, F1, F)","I = init(Its) -> ( ir_xinit(Its, Pq, P2, F, F1) -> true ; ir_xp(Pq, '{', Pb), ir_xskip(Pb, ['}'], 2000, P2), F = F1 )   % each item, its own columns (1.6.196, ir_xinit/5)")
new[4]=g[4]
new[5]=o[5]+g[5]; new[6]=o[6]+g[6]; new[7]=o[7]+g[7]
new[8]=sub(o[8],"ir_enif_value(N, FPs), V = Addr, T = ptr","ir_enif_value(N, FPs), ir_fn_value(Addr, V), T = ptr")
new[9]=g[9]
new[10]=sub(o[10],"ir_arr_target(LT, operands(RT)), ir_operand_shown","ir_arr_target(LT, operands(RT)), ( ( ir_vec_ll(LL) ; ir_vec_ll(RL) ) -> ir_vec_pair(BinOp, L, LT, LL, R, RT, RL) ; true ), ir_operand_shown")
new[11]=[l for l in g[11].split('\n') if 'ir_vec_pair' in l][0]+'\n'+o[11]
new[12]=o[12]+g[12]; new[13]=o[13]
new[14]=[l for l in g[14].split('\n') if "w(psabi(" in l][0]+'\n'+sub(o[14],"append([Now, Ks], Fwd00) ; append([Now, Ks, Late, Rs], Fwd00)","append([Now, Ks], Fwd00) ; append([Now, Ks, Late1, Rs, CGs], Fwd00)")
new[15]=sub(o[15],"ir_switch_literal(E), ir_switch_operand(E, T0, L0)","ir_switch_literal(E), ( ir_vec_ll(L0) -> ir_vec_shown(E, T0, TS) ; TS = T0 ), ir_switch_operand(E, TS, L0)")
new[16]=o[16]+g[16]
new[17]=sub(o[17],"ir_vm_params(Params), ir_incomplete_poison","ir_vm_params(Params), ir_psabi_def(Sto, Ret, Params), ir_incomplete_poison")
new[18]=sub(o[18],"NkA, LfA, Coro","NkA, LfA, AuA, Coro")
new[19]=o[19]+g[19]
for k in range(19,0,-1): conf(p,k,new[k])
r(p,"S = s(L0, C0, _, _, _), nb_setval('$ir_line', L0)","S = s(L0, C0, _, _, _, _), nb_setval('$ir_line', L0)")
