exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp_expr.pl'; t=rd(p); h="cpp_expr_logic(Ctx, Op, A1, B, bin(Op, A1, B1)) :- nb_current('$ccl_vecs', yes),"; a=t.index(h); b=t.index("\n",a)+1; print(t[a:b]); t=t[:a]+t[b:]; wr(p,t)
