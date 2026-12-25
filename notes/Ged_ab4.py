exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp.pl'; t=rd(p); a=t.index("%% THE BRACES OF AN ANONYMOUS STRUCT IN ITS HOLDER'S LIST"); b=t.index("%% THE PROGRAM'S OWN FAILED STATIC ASSERTION IS ITS ERROR",a); x=t[a:b]
assert all(l=='' or l.startswith(('%','cpp_ab','cpp_anon_braces','   ')) for l in x.split('\n')),[l[:80] for l in x.split('\n') if not (l=='' or l.startswith(('%','cpp_ab','cpp_anon_braces','   ')))]
t=t[:a]+t[b:]; wr(p,t)
r(p,"cpp_text_units(Units0k, Units0y), cpp_anon_braces(Units0y, Units0x),","cpp_text_units(Units0k, Units0x),")
p='library/ccl_cpp_expr.pl'; t=rd(p); a=t.index("cpp_expr(Ctx, assign('=', A, init(Items)), E) :- nb_current('$cpp_ab_at', typed)"); b=t.index("\n",t.index("\n",a)+1)+1; t=t[:a]+t[b:]; wr(p,t)
r(p,"( cpp_ab_here(PT, A, A1) -> true ; A1 = A ), cpp_default_ctor_fault(PT, A1, _).","cpp_default_ctor_fault(PT, init(Items), _).")
r(p,"( cpp_ab_here(PT, A, A1) -> true ; A1 = A ), ( catch(cpp_default_ctor_fault(PT, A1, W0), error(not_lowered(_), _), fail) -> W = W0 ; cpp_cand_arg(call, fn, PT1, A1, V, _), cpp_cand_arg_word(V, PT1, A1, W) ).","( catch(cpp_default_ctor_fault(PT, init(Items), W0), error(not_lowered(_), _), fail) -> W = W0 ; cpp_cand_arg(call, fn, PT1, A, V, _), cpp_cand_arg_word(V, PT1, A, W) ).")
p='library/ccl_cpp_stmt.pl'; t=rd(p); a=t.index("cpp_copies(call(F, Args), E) :- nb_current('$cpp_ab_at', typed)"); b=t.index("\n",a)+1; t=t[:a]+t[b:]; wr(p,t)
