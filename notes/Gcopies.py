import sys
M='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m'; T=M+'/end/Gt/'
ns={}; exec(open(M+'/out/G/copies.py.old').read(),ns); C=[list(c) for c in ns['COPIES']]; by={c[0]:c for c in C}
I='library/ccl_cpp_init.pl'; E='library/ccl_cpp_expr.pl'; X='library/ccl_cpp_stmt.pl'; P='library/ccl_cpp.pl'; R='library/ccl_ir.pl'; Y='library/ccl_syntax.pl'; Q='library/ccl_pp.pl'; F='library/ccl_infer.pl'; A='library/ccl_cpp_layout.pl'; G='library/ccl_cpp_mangle.pl'; B='library/ccl_tbuiltin.pl'
def u(i,f,o,n,fx=None,w=None):
    if i not in by: by[i]=[i,f,o,n,fx,w]; C.append(by[i])
    c=by[i]; c[1]=f; c[2]=o; c[3]=n
    if fx: c[4]=fx
    if w: c[5]=w
u('G37',I,"N \\== '$vptr', N \\== anon, ( MT0 = ref(_, _)","N \\== '$vptr', ( MT0 = ref(_, _)")
u('G41','library/ccl_cpp_overload.pl',"    (   ( cpp_elem_class(ET, EC), ( cpp_dtor(EC, _) ;","    (   ( fail, cpp_elem_class(ET, EC), ( cpp_dtor(EC, _) ;")
u('G52','library/ccl_cpp_lambda.pl',"cpp_tag_step(enum, S, Ss, Ss1) ), !, cpp_first_return_in_(Ss1, Ctx, E).","cpp_tag_step(enum, S, Ss, Ss1) ), fail, cpp_first_return_in_(Ss1, Ctx, E).")
u('G57',Y,"append(A, A2, A3) }, ccl_class_twin(K, anon, Ms, Ms1), { ccl_make_class(K, anon, Bs, Ms1, A3, T) }.","append(A, A2, A3) }, { Ms1 = Ms }, { ccl_make_class(K, anon, Bs, Ms1, A3, T) }.")
u('G95',Q,"    ;   pp_streaming, ccl_rc_on, pp_missing_words(Spec0, From, fatal, M) -> pp_cut(","    ;   fail, pp_streaming, ccl_rc_on, pp_missing_words(Spec0, From, fatal, M) -> pp_cut(")
u('G96',R,"( nb_current('$ccl_cut_fn', fn(Name)) -> append([Now, Ks], Fwd00) ;","( fail -> append([Now, Ks], Fwd00) ;")
u('G100',Q,"pp_own_conds_end(Path) :- pp_guard_warn(Path), ( pp_is_cut -> true ;","pp_own_conds_end(Path) :- pp_guard_warn(Path), ( fail -> true ;")
u('G101',Q,"pp_cond_end :- pp_is_cut, !.","pp_cond_end :- fail.")
u('G103',Y,"ccl_vec_specs(S0, S) :- ( nb_current(","ccl_vec_specs(S0, S) :- ( fail, nb_current(")
u('G104',Y,"ccl_vec_type(K, E, L, T0, T) :- ccl_vec_bad(","ccl_vec_type(K, E, L, T0, T) :- fail, ccl_vec_bad(")
u('G105',Y,"ccl_vec_specs([D], [D]) :- compound(D),","ccl_vec_specs([D], [D]) :- fail, compound(D),")
u('G121',B,"\\+ ir_tb_inlined(N, NT), \\+ ir_tb_internal(N), Kd = ","\\+ ir_tb_inlined(N, NT), Kd = ")
u('G123',Y,"ccl_alignas_at(E, L) :- ( ccl_prog_text ->","ccl_alignas_at(E, L) :- ( fail, ccl_prog_text ->",['alignenum1.c','alignunder1.c'],"an alignment's line is kept")
u('G124',Y,"M > 0, M /\\ (M - 1) =:= 0,\n        catch(( ccl_resolve_type(T, R), ccl_size_align(R, _, A) ), _, fail), integer(A), M < A,","M > 0, M /\\ (M - 1) =:= 0,\n        catch(( ccl_resolve_type(T, R), ccl_size_align(R, _, A) ), _, fail), integer(A), M > A,")
u('G125','library/ccl_cpp_template.pl',"cpp_inst_member_fault(M, _, fault(['requested alignment is not a power of 2'])) :- (","cpp_inst_member_fault(M, _, fault(['requested alignment is not a power of 2'])) :- fail, (")
u('G127',E,"nb_getval('$cpp_in_lib', no) -> atomic_list_concat(['cannot use builtin operator ''<=>''","fail -> atomic_list_concat(['cannot use builtin operator ''<=>''")
u('G128',A,"cpp_defaulted_ordering(base(_, [auto]), Pieces, _, _) :- nb_getval('$cpp_in_lib', no),","cpp_defaulted_ordering(base(_, [auto]), Pieces, _, _) :- fail, nb_getval('$cpp_in_lib', no),")
u('G138',G,"( append(Fs, Rs, As0), Rs \\= [pack(_)] -> append(Fs, [pack(Rs)], As) ; As = As0 )","( fail -> append(Fs, [pack(Rs)], As) ; As = As0 )")
u('G139',G,"atomic_list_concat(['Xsp', C1, 'E', C2], Canon), atomic_list_concat(['Xsp', T1, 'E', T2], Text)","atomic_list_concat(['X', C1, 'E', C2], Canon), atomic_list_concat(['X', T1, 'E', T2], Text)")
# the anonymous struct's braces, by the trunk's '$cpp_anon_grp'
for i in ('G191','G192','G193','G194','G195','G196','G197','G198','G199','G200','G201','G202','G203','G204','G205','G206','G207','G209','G210','G211','G212','G213','G214','G215','G216','G231','G238','G239'): del by[i]
C=[c for c in C if c[0] in by]
u('G191',A,"assertz('$cpp_anon_grp'(C, N1, K)), cpp_note","true, cpp_note",['anonbr1.cpp','anonbr2.cpp'],"the braces of an anonymous struct in its holder's list")
u('G192',X,"maplist(=('$no_item'), Hs), append(Js0, Hs, Js)","Hs = Hs, Js = Js0",['anonbr6.cpp','anonbr4.cpp'],"... a member that the inner list gives nothing has its default")
u('G193',X,"cpp_lse_mem(['$end'], _, _, _, _) :- !, throw('$cpp_lse_past').","cpp_lse_mem(['$end'], _, _, _, _) :- !, fail.",['anonbr3.cpp','anonbr14.cpp'],"... one item too many inside is an error")
u('G194',X,"cpp_agg_dmi(C, Obj, D0, D) :- cpp_dflt_unhide(D0, C, D00),","cpp_agg_dmi(C, Obj, D0, D) :- D00 = D0,",['anonbr7.cpp','anonbr13.cpp'],"... a default that names a member is the class's, whatever local has the name")
u('G195',X,"cpp_list_sans_empty(drop, Ret, init(Items1), I1), cpp_init_convs(Ret","I1 = init(Items1), cpp_init_convs(Ret",['anonbr2.cpp','aggbase2.cpp','aggbase3.cpp'],"... a return's list")
u('G202',E,"cpp_list_misfit(T, Vs0) :- Vs0 = [_|_], cpp_list_grouped(T, Vs0, Vs),","cpp_list_misfit(T, Vs0) :- Vs0 = [_|_], Vs = Vs0,",['anonbr4.cpp','anonbr5.cpp'],"... an assignment's list is held to the members that its braces give")
u('G203',P,"cpp_list_grouped(T0, Vs0, Vs), cpp_agg_ptr_walk(","Vs = Vs0, cpp_agg_ptr_walk(",['anonbr5.cpp','anonbr15.cpp'],"... a pointer member's item, an overload's argument too")
u('G206',P,"cpp_list_grouped(T0, Vs0, Vs), cpp_agg_hidden_walk(","Vs = Vs0, cpp_agg_hidden_walk(",['refagg3.cpp'],"... an item for a class that is no aggregate and has no constructor")
u('G207',P,"cpp_agg_placed(_, Data0, Items, Vs) :- cpp_designated(Items), !,","cpp_agg_placed(_, Data0, Items, Vs) :- cpp_designated(Items), fail,",['refagg2.cpp'],"a reference member that a designated list gives none")
u('G209',P,"findall(V, member(item(_, V), Items), Vs0), cpp_list_holed(T0, Vs0, Vs).","findall(V, member(item(_, V), Items), Vs), T0 = T0.",['refagg1.cpp'],"... that an anonymous struct's own braces give none")
u('G210',P,"    ->  (   V == '$no_item' -> cpp_agg_elide_take(","    ->  (   fail -> cpp_agg_elide_take(",['refagg1.cpp','refagg2.cpp'],"... before an item of a later member")
u('G211',P,"!, cpp_default_objects(ctor, L, Sto, [var(N, T0, I0)]),   % a reference member that no item gives","!,",['refagg1.cpp'],"... of an object of file scope that the run time binds")
u('G212',F,"memberchk(member(_, anon, _), SMs) -> ccl_init_named(","fail -> ccl_init_named(",['bfdesig1.c','anonbr15.cpp'],"a list made positional has no place for an unnamed bit-field")
u('G213',R,"ccl_init_at(Ms, I1, I2), length(Ms, K), I2 < K","I2 = I1, length(Ms, K), I2 < K",['bfdesig1.c','bfdesig2.c'],"... the place after a deep designator is none")
u('G214',R,"ccl_members_of(TT, Ms) -> ccl_init_at(Ms, 0, I) ; I = 0 ), append(P, [I], P1)","ccl_members_of(TT, Ms) -> I = 0 ; I = 0 ), append(P, [I], P1)",['bfdesig2.c'],"... nor is a struct's first place")
u('G215',R,"S = class(_, N, _, _) ), atom(N), N \\== anon.","S = class(_, N, _, _) ), atom(N).",['anonbr16.cpp'],"a struct of no tag has no name to be incomplete")
# the lists of members, bases and temporaries
u('G217',I,"cpp_braced_args(N, ['$braced'(X)|Xs], As) :- !, ( cpp_braced_agg(N, [X|Xs]) ->","cpp_braced_args(N, ['$braced'(X)|Xs], As) :- !, ( Xs == [], fail ->",['agglist1.cpp'],"a member's braces over an aggregate class are its list")
u('G218',I,"cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, ['$agg_list'(Items)]), Inits), !,","cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, ['$agg_list'(Items0)]), Inits), !, Items0 = [I91|_], Items = [I91],",['agglist1.cpp'],"... several items, each a member's")
u('G220',I,"cpp_base_agg(L, B, Pl, ['$agg_list'(Items)], _, Ss) :- !,","cpp_base_agg(L, B, Pl, ['$agg_list'(Items0)], _, Ss) :- !, Items0 = [I91|_], Items = [I91],",['agglist1.cpp'],"... a base's braced list")
u('G229',I,"cpp_base_agg(L, B, Pl, [init(Items)], _, Ss) :- nb_getval('$cpp_in_lib', no),","cpp_base_agg(L, B, Pl, [init(Items)], _, Ss) :- fail, nb_getval('$cpp_in_lib', no),",['agglist6.cpp'],"... a base from a parenthesized list, `V({ \"b\", 2 })'")
del by['G230']; C=[c for c in C if c[0]!='G230']
u('G221',I,"cpp_member_inits([member(MT, N, _)|_], Inits, _, L, _, _) :- \\+ ccl_std_at_least(20),","cpp_member_inits([member(MT, N, _)|_], Inits, _, L, _, _) :- fail, \\+ ccl_std_at_least(20),",['agglist3.cpp'],"parentheses over an aggregate's member below C++20")
u('G222',I,"cpp_paren_init_line(N, L, PL) :- integer(L), nb_current('$ccl_minits', Es),","cpp_paren_init_line(N, L, PL) :- fail, integer(L), nb_current('$ccl_minits', Es),",['agglist3.cpp'],"... at the mem-initializer's own line")
u('G225',X,"cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, ctor([init(Items)]))|Vs], Pieces) :- cpp_paren_list_agg(T0, Items), !,","cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, ctor([init(Items)]))|Vs], Pieces) :- cpp_paren_list_agg(T0, Items), fail,")
u('G226',P,"cpp_item(declaration(L, Sto, B, Vs0), Out) :- cpp_paren_list_vars(Vs0, Vs), !,","cpp_item(declaration(L, Sto, B, Vs0), Out) :- cpp_paren_list_vars(Vs0, Vs), fail,")
del by['G219']; C=[c for c in C if c[0]!='G219']
del by['G227']; C=[c for c in C if c[0]!='G227']
del by['G228']; C=[c for c in C if c[0]!='G228']
del by['G234']; C=[c for c in C if c[0]!='G234']
u('G236',E,"cpp_quiet_type(Ctx, A, _, T0), ccl_unref(T0, T1), cpp_list_target(T1, Items), ir_unqual(T1, T), !,","cpp_quiet_type(Ctx, A, _, T0), ccl_unref(T0, T1), cpp_list_target(T1, Items), ir_unqual(T1, T), fail,")
u('G237',I,"    S0 = '$inits'([expr(L, assign('=', id(N), E))]), ( Ctx == none","    S0 = expr(L, assign('=', id(N), E)), ( Ctx == none")
u('G241',X,"( Top == drop, cpp_empty_class(B) -> Js = Js1","( fail -> Js = Js1")
u('G242',X,"ccl_resolve_type(T, arr(_, ET)), !, findall(I, ( member(I0, Is0), cpp_lse_item(ET, I0, I) ), Is).","ccl_resolve_type(T, arr(_, ET)), !, ET = ET, Is = Is0.")
u('G244',X,"cpp_lse_item(base([], [typedef(B)]), I0, I1), Js = [I1|Js1]","I1 = I0, Js = [I1|Js1]",['aggbase5.cpp'],"... in a base's own list")
del by['G245']; C=[c for c in C if c[0]!='G245']
u('G246',E,"cpp_agg_skip_bases(C1, Items0, Items), cpp_list_sans_empty(keep, T, init(Items), IL)","Items = Items0, IL = init(Items)")
del by['G247']; C=[c for c in C if c[0]!='G247']
u('G250',E,"cpp_list_sans_empty(keep, T, init(Items0), IL), cpp_set_items(IL, T, IS), ccl_gensym('$new', P)","IL = init(Items0), cpp_set_items(IL, T, IS), ccl_gensym('$new', P)")
u('G251',E,"V = init(_) -> cpp_list_sans_empty(drop, T, V, V2), V1","V = init(_) -> V2 = V, V1")
u('G252',E,"cpp_list_sans_empty(keep, T, init(Is0), IL), cpp_set_items(IL, T, IS).","IL = init(Is0), cpp_set_items(IL, T, IS).")
u('G253',X,"cpp_list_sans_empty(keep, MT, init(Items0), I1), cpp_init_place(MT,","I1 = init(Items0), cpp_init_place(MT,")
u('G254',E,"cpp_expr(Ctx, '$cpp_dyn_record'(T0, I0), compound_lit(T, I2)) :- !, cpp_type(T0, T), cpp_list_sans_empty(drop, T, I0, I),","cpp_expr(Ctx, '$cpp_dyn_record'(T0, I0), compound_lit(T, I2)) :- !, cpp_type(T0, T), I = I0,")
u('G255',I,"cpp_type(T0, T1a), cpp_list_sans_empty(drop, T1a, I00, I),","cpp_type(T0, T1a), I = I00,")
u('G261',X,"cpp_il_item(ET, E1, E2a), cpp_list_sans_empty(drop, ET, E2a, E2)","cpp_il_item(ET, E1, E2a), E2 = E2a")
u('G262',X,"( Sp = struct(_, Ms) -> true ; Sp = union(_, Ms) ), is_list(Ms), findall(M,","Sp = struct(_, Ms), is_list(Ms), findall(M,",['aggbase1.cpp','aggbase2.cpp','aggbase3.cpp'],"... of a union's first member")
u('G243',X,"%s","%s")
u('G248',E,"%s","%s"); u('G249',E,"%s","%s"); u('G256',I,"%s","%s"); u('G257',X,"%s","%s")
for i in ('G243','G248','G249','G256','G257'): del by[i]
C=[c for c in C if c[0] in by]
u('G263',B,"ir_tb_wide_arg([], As, T) :- member(A, As),","ir_tb_wide_arg([], As, T) :- fail, member(A, As),",['vecavx2.c','vecavx2.cpp'],"a wide vector past the parameters")
u('G264',R,"avx ), ccl_tb_on, \\+ ir_tb_has(F) ))","avx ), \\+ catch(pp_predef_macro('__AVX__', _, _), _, fail) ))",['test/c/group196/K/iafeat1.c'],"a definition's own target attribute has the feature")
def gone(*L):
    global C
    for k in L: by.pop(k,None)
    C=[c for c in C if c[0] in by]
gone('G143','G81','G97','G223','G258')   # the trunk's: a header's #error, T({ a, b }) and X{ { a, b } }
for k in ('G89','G90','G91','G93'): by[k][4]=['libcfg8.c','libcfg8.cpp']
by['G92'][4]=['libcfg9.c']; by['G99'][4]=['missinc4.c']
u('G166',R,"is_list(Q1), memberchk(volatile, Q1) ), catch(ccl_is_integer(T)","is_list(Q1), fail ), catch(ccl_is_integer(T)",None,"a const volatile object is loaded (driver: `load volatile' in the IR of conds1.c)")
u('G265','library/ccl_driver.pl',"dr_note_line(NF, NL, [NT])), dr_fw_missing_word(P1, L, M).","dr_note_line(NF, NL, [NT])).",['fwnone1.c'],"the note of a framework that holds no such header, after the words before it")
u('G266',R,"( nb_current('$san', on) -> findall(x(L, C, K, V), member(x(_, _, K, V), X00), X0) ; X0 = X00 )","X0 = X00",['test/c/group196/K/ubsan2.c'],"a sanitizer's place in a macro is the macro's name")
u('G267',R,"\\+ nb_current('$ccl_vecs', yes), !, ir_or_prec(Op, A, B), ir_scalar_pair(A, B)","\\+ nb_current('$ccl_vecs', yes), !, ir_scalar_pair(A, B)",['orprec1.c'],"`&&' within `||' in a truth value's place")
u('G268',R,"ir_if_parts(bin(Op, A, B), LT, LF, At, S) :- ir_or_prec(Op, A, B),","ir_if_parts(bin(Op, A, B), LT, LF, At, S) :-",['test/c/group196/K/wprec1.c'],"... and in an if's condition")
u('G170',Y,"ccl_var_init(ctor([E])), { E \\= init(_), \\+ ( E = id(N9),","ccl_var_init(ctor([E])), { fail, E \\= init(_), \\+ ( E = id(N9),")
u('G269',Y,"\\+ ( E = id(N9), atom(N9), ccl_prog_text, \\+ ccl_use_in_tmpl, \\+ ccl_use_known(N9), dr_tok_undeclared(N9) ) }, !.","true }, !.",['test/c/group196/J/badargs1.cpp'],"... but over a name that nothing declares, the vexing parse")
out=['COPIES = [']
for c in C: out.append('    (%r, %r, %r, %r, %r, %r),'%tuple(c))
out.append(']'); open(M+'/out/G/copies.py','w').write('\n'.join(out)+'\n')
print(len(C))
