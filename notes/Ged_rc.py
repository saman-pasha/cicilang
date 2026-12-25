from Ged import *
p='library/ccl_recover.pl'
m=list(C.finditer(rd(p))); assert len(m)==4
o=m[0].group(1); a="ir_expr(X, _, T0, L0), ir_switch_literal(X), ir_switch_operand(X, T0, L0)"; assert o.count(a)==1
conf(p,4,'ours'); conf(p,3,'ours'); conf(p,2,'ours')
conf(p,1,o.replace(a,"ir_expr(X, _, T0, L0), ir_switch_literal(X), ( ir_vec_ll(L0) -> ir_vec_shown(X, T0, TS) ; TS = T0 ), ir_switch_operand(X, TS, L0)"))
