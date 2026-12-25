import sys
D='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Gt/'
def r(f,o,n,c=1):
    p=D+f; t=open(p,encoding='utf-8').read(); k=t.count(o)
    if k!=c: print('COUNT',f,k,o[:80]); sys.exit(1)
    open(p,'w',encoding='utf-8').write(t.replace(o,n))
T='library/ccl_tbuiltin.pl'; I='library/ccl_ir.pl'; V='library/ccl_driver.pl'
r(T,"ir_tb_target_call(N, T, Ps, RT) :- (","ir_tb_target_call(N, T, Ps, As, RT) :- (")
r(T,"""    ( member(P, Ps), ( P = param(PT, _) ; P = param(PT, _, _) ), ir_tb_wide(PT, Fe), ir_tb_wide_said(argument, PT, Fe, Ws, N, T) -> true
""","""    ( ir_tb_wide_arg(Ps, As, PT), ir_tb_wide(PT, Fe), ir_tb_wide_said(argument, PT, Fe, Ws, N, T) -> true
""")
r(T,"""%% units clang's warning [-Wpsabi]; the first such argument alone, then the result
""","""%% units clang's warning [-Wpsabi]; the first such argument alone, then the result; an argument past the parameters by its own type
%% (1.6.196), and clang 23 says `AVX vector' of each width
ir_tb_wide_arg([P|Ps], As, T) :- ( ( P = param(T, _) ; P = param(T, _, _) ) ; ( As = [_|As1] -> true ; As1 = [] ), ir_tb_wide_arg(Ps, As1, T) ).
ir_tb_wide_arg([], As, T) :- member(A, As), catch(ccl_type_of(A, T), _, fail), nonvar(T).
""")
r(T,"""\\+ ir_tb_internal(N), Kd = ' [-Wpsabi]'
""","""\\+ ir_tb_internal(N), Kd = ' [-Wpsabi]'
""")
r(T,"""    ( catch(ir_type_aka(T, TT), _, fail) -> true ; TT = '?' ), ( F == avx -> Av = 'AVX' ; Av = 'AVX512' ), ir_tb_vector_words(T, Vw),
    atomic_list_concat([Av, ' vector ', K, ' of type \\'', TT, '\\'', Vw, ' without \\'', F, '\\' enabled changes the ABI'], M), ir_warn(say(M, Kd, [])).
""","""    ( catch(ir_type_aka(T, TT), _, fail) -> true ; TT = '?' ), ir_warn(psabi(K, TT, F, Kd)).
""")
p=D+T; t=open(p).read(); a=t.index("ir_tb_vector_words(T, W) :-"); b=t.index("\n",a)+1; t=t[:a]+t[b:]; assert 'ir_tb_vector_words' not in t; open(p,'w').write(t)
r(I,"( ir_file_fn_addr(Addr) -> ir_target_call(N, T0, Ps, RT) ; true ),","( ir_file_fn_addr(Addr) -> ir_target_call(N, T0, Ps, Args, RT) ; true ),")
r(I,"    ir_target_call(N, T0, Ps, RT),   %","    ir_target_call(N, T0, Ps, Args, RT),   %")
r(I,"ir_target_call(N, T, Ps, RT) :- ( ( nb_current('$ir_wide_vec', W), W > 16 ; ir_gattr_any(N, T, target(_)) ), dr_cpu_x86 -> ccl_tb_on, ir_tb_target_call(N, T, Ps, RT) ; true ).",
"ir_target_call(N, T, Ps, As, RT) :- ( ( nb_current('$ir_wide_vec', W), W > 16 ; ir_gattr_any(N, T, target(_)) ), dr_cpu_x86 -> ccl_tb_on, ir_tb_target_call(N, T, Ps, As, RT) ; true ).")
p=D+I; t=open(p).read()
for h in ["ir_psabi_call(Callee, RT, Ps, Args) :-","ir_psabi_call(_, _, _, _).","ir_psabi_callee(Callee) :-","ir_psabi_args(Ps, [A|As]) :-","ir_psabi_one(K, T) :-"]:
    a=t.index("\n"+h)+1; b=t.index("\n",a)+1; t=t[:a]+t[b:]
open(p,'w').write(t)
r(I," ir_psabi_call(Callee, RT, Ps, Args),","")
r(I,"ir_psabi_word(K, T, psabi(K, A, F)) :-","ir_psabi_word(K, T, psabi(K, A, F, ' [-Wpsabi]')) :-")
r(I,"w(psabi(_, _, _), _, _)","w(psabi(_, _, _, _), _, _)",3)
r(V,"dr_warn_words(psabi(K, A, F), M, ' [-Wpsabi]') :- !,","dr_warn_words(psabi(K, A, F, Fl), M, Fl) :- !,")
r(V,"ir_psabi_call/4","ir_psabi_def/3, ir_tb_wide_said/6")
