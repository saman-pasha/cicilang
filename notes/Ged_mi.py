exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp_expr.pl'; t=rd(p)
for h in ["cpp_expr(Ctx, braced_temp(ccast(functional, T, I)), E) :- cpp_paren_list(T, []),"]:
    a=t.index(h); b=t.index("\n",a)+1; print(t[a-400:a]); t=t[:a]+t[b:]
h="cpp_expr(Ctx, call(id(C), [init(Items)]), E) :- atom(C), \\+ cpp_local(C), cpp_paren_list("; a=t.index(h); b=t.index("\n",a)+1; t=t[:a]+t[b:]
wr(p,t)
r('library/ccl_ir.pl',"is_list(Q), memberchk(const, Q), \\+ memberchk(volatile, Q),\n    ( T0 == own","is_list(Q), memberchk(const, Q),\n    ( T0 == own")
