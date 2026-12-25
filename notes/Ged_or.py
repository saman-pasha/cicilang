exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_ir.pl'
r(p,"ir_expr_(bin('||', A, B), _, _, _) :- nb_current('$dr_wextra', yes), ir_wx(ir_prec_warn('||', A, B)), fail.","ir_expr_(bin('||', A, B), _, _, _) :- ir_or_prec('||', A, B), fail.")
r(p,"\\+ nb_current('$ccl_vecs', yes), !, ir_scalar_pair(A, B), ir_logic_const_warn(Op, A, B), ir_logic_i1(Op, A, B, C).","\\+ nb_current('$ccl_vecs', yes), !, ir_or_prec(Op, A, B), ir_scalar_pair(A, B), ir_logic_const_warn(Op, A, B), ir_logic_i1(Op, A, B, C).")
r(p,"ir_if_parts(bin(Op, A, B), LT, LF, At, S) :- ir_scalar_pair(A, B),","ir_if_parts(bin(Op, A, B), LT, LF, At, S) :- ir_or_prec(Op, A, B), ir_scalar_pair(A, B),")
r(p,"ir_logic_const_warn(_, _, _).\n","ir_logic_const_warn(_, _, _).\nir_or_prec(Op, A, B) :- ( Op == '||', nb_current('$dr_wextra', yes) -> ir_wx(ir_prec_warn('||', A, B)) ; true ).\n")
