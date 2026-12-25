import re
C=re.compile(r'<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',re.S)
def res(p,fs):
    t=open(p,encoding='utf-8').read(); ms=list(C.finditer(t)); assert len(ms)==len(fs),(p,len(ms),len(fs)); out=[]; k=0
    for m,f in zip(ms,fs): out+=[t[k:m.start()],f(m.group(1),m.group(2))]; k=m.end()
    open(p,'w',encoding='utf-8').write(''.join(out)+t[k:])
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:80]); return s.replace(a,b)
ours=lambda o,t:o; theirs=lambda o,t:t; both=lambda o,t:o+t
res('library/ccl_check.pl',[ours])
def cpp6(o,t):
    L=o.split('\n'); assert 'cpp_default_noted(L, N, W0, W).' in L[0]
    T=t.split('\n'); return one(L[0],'cpp_default_noted(L, N, W0, W).','cpp_default_noted(L, N, W0, W), cpp_dflt_bad_note(D).')+'\n'+L[1]+'\n'+'\n'.join(T[1:])
res('library/ccl_cpp.pl',[cpp6]); res('library/ccl_cpp_class.pl',[ours,ours])
def e11(o,t):
    i=t.index("%% ... C++20's AGGREGATE MADE OF A SCALAR BY A CAST"); return o+t[:i]
res('library/ccl_cpp_expr.pl',[ours,ours,both,ours,ours,e11,ours])
res('library/ccl_cpp_stmt.pl',[both]); res('library/ccl_cpp_template.pl',[theirs])
def ir4(o,t):
    l=[x for x in t.split('\n') if 'ir_sized_text' in x][0]; r=[x for x in o.split('\n') if x.startswith('ir_opnd_text(E, T, A)')]; assert len(r)==1
    return o.replace(r[0],l)
res('library/ccl_ir.pl',[ir4])
def r2(o,t):
    t=one(t,"        reverse(New, Fwd00), ir_rc_inst_open(","        partition(ir_rc_pe_end, Mine, Ends, MineE), reverse(New, Fwd00), ir_rc_inst_open(")
    t=one(t,"ir_rc_after_semi(Mine, [], Afts), exclude(ir_rc_is_after(Afts), Mine, Mine9)","ir_rc_after_semi(MineE, [], Afts), exclude(ir_rc_is_after(Afts), MineE, Mine9)")
    return one(t,"ir_rc_insert(Mine2, Fwd, Fwd0),","ir_rc_insert(Mine2, Fwd, FwdE), ir_rc_insert(Ends, FwdE, Fwd0),")
def r5(o,t): return one(o,"ir_rc_cases([case(L, X, S)|Is]) :- !, ","ir_rc_cases([case(L, X, S)|Is]) :- !, ( integer(L) -> ir_rc_case_flush(L) ; true ), ")
def r6(o,t): return one(o,"ccl_rc_begin :- ","ccl_rc_begin :- nb_setval('$ccl_rc_calls', []), ")
def r11(o,t): return t.split('\n')[0]+'\n'+o
res('library/ccl_recover.pl',[both,r2,r5,r6,r11])
def s6(o,t):
    print(t); return one(t,"{ ccl_friend_unpend(Pd, M) }.","{ ccl_friend_unpend(Pd, M), ccl_friend_default(L, M) }.")
def s8(o,t):
    a=t.split('\n')[0]; print(a); a="ccl_ctor_inits(Env, _, Inits) --> ccl_p(':'), !, ccl_comma_here(S0), { b_setval('$ccl_minit', yes) }, ccl_init_list(Env, Inits), { b_setval('$ccl_minit', no), ccl_deleg_alone(S0, Inits) }.   % in the constructor, whose name `__func__' is there (1.6.218, ccl_name_outside/2)"
    return a+'\n'+'\n'.join(t.split('\n')[1:])
def s11(o,t): return t
res('library/ccl_syntax.pl',[s6,s8,ours,s11])
p='library/ccl_syntax.pl'; t=open(p,encoding='utf-8').read()
l=[x for x in t.split('\n') if 'ccl_sub_id_ahead' in x or 'ccl_sub_declares(D) :-' in x]; print([x[:150] for x in l])
