R = 'library/ccl_recover.pl'
COPIES = [
 ('J1', 'library/ccl_driver.pl', "( nb_current('$ccl_why', yes) -> nb_setval('$ir_goon', no) ; nb_setval('$ir_goon', yes) )", "nb_setval('$ir_goon', no)", ['fns1.c', 'fns3.cpp'], "the build ends at the first error of the lowering"),
 ('J2', 'library/ccl_driver.pl', "( ( nb_current('$ccl_why', yes) ; memberchk(ast, Options) ) -> nb_setval('$ccl_goon', no) ; nb_setval('$ccl_goon', yes) )", "nb_setval('$ccl_goon', no)", ['stop1.c', 'hdrerr1.c', 'cppitem1.cpp'], "the read ends at its first error"),
 ('J3', R, "ir_rc_over(_, Q0, Q1, bad) :- ( Q0 == bad ; Q1 == bad ), !.", "ir_rc_over(_, Q0, Q1, bad) :- ( Q0 == worse ; Q1 == worse ), !.", ['fns2.c', 'walk5.c', 'walk1.c'], "an expression over a refused operand says its own error too"),
 ('J4', R, "( X == own ; X = own(_) ; X = release(_) ; X = '$autodrop'(_) ; X = defer(_, _, _) ), !.", "X == '$never', !.", ['test/c/safe/release_noptr.c', 'test/c/safe/flow_escapes.c'], "a function that owns loses the safe part's word"),
 ('J5', R, "-> exclude(ir_rc_pend_safe, Mine0, Mine) ; Mine = Mine0 )", "-> Mine = Mine0 ; Mine = Mine0 )", ['implptr1.c', 'implptr2.c', 'walk1.c'], "the safe part's word beside clang's error of the function"),
 ('J6', R, "ir_rc_put(w(err(E, N), P, L)) :- E = error(not_lowered(incomplete_tentative(_)), _),", "ir_rc_put(w(err(E, N), P, L)) :- E = error(not_lowered('$never'), _),", ['notes2.c', 'tent2.c'], "a tentative definition's error at its line"),
 ('J7', 'library/ccl_pp.pl', "pp_error_on(L, M), ( ccl_rc_on -> Ls1 = Ls ; Ls1 = [] ).", "pp_error_on(L, M), Ls1 = [].", ['dirs3.c', 'attrs2.c'], "the lines after an #error are not read"),
 ('J8', 'library/ccl_pp.pl', "length(St0, D0), D0 >= 200, !,", "length(St0, D0), D0 >= 2000000, !,", ['deep1.c'], "a header that includes itself with no end ends the run"),
 ('J9', R, "'$ir_rec']).\nir_rc_snap", "'$ir_rec'], _).\nir_rc_snap", ['walk1.c'], "the walk's state is not kept"),
 ('J10', R, "ir_rc_abs(call(id(F), [A]), W) :- memberchk(F, [abs,", "ir_rc_abs(call(id(F), [A]), W) :- memberchk(F, ['$never',", ['absptr1.c'], "the absolute value of a pointer says no word"),
 ('J11', 'library/ccl_ir.pl', "(   PH = p(V, L0), Lo =< V -> Os = [o(L, V, L0)|Os1]", "(   PH = p(V, L0), Lo < V -> Os = [o(L, V, L0)|Os1]", ['ranges3.c'], "a range that begins at the last one's end"),
 ('J12', R, "cpp_rc_mentions(S, Ps) :- Ps \\== [], ck_sub_term(N, S)", "cpp_rc_mentions(S, Ps) :- Ps == [], ck_sub_term(N, S)", ['cppstmt3.cpp'], "a statement over a name that is no declaration says its error"),
 ('J13', R, "%% ... an object of a class that no constructor makes is one of its class still, whose members the later statements name\ncpp_rc_plain_decl(", "%% ... an object of a class that no constructor makes is one of its class still, whose members the later statements name\ncpp_rc_plain_decl(_, _, _, _, _) :- !, fail.\ncpp_rc_plain_decl(", ['cppstmt2.cpp'], "an object that no constructor makes is no declaration"),
 ('J14', R, "cpp_rc_units(U0, U) :- \\+ ir_rc_on, !, ir_cpp_note_tags(U0), ccl_cpp_units(U0, U).", "cpp_rc_units(U0, U) :- !, ir_cpp_note_tags(U0), ccl_cpp_units(U0, U).", ['cppredef1.cpp', 'hdrerr2.cpp'], "the unit's own passes end at their first error"),
 ('J15', R, "memberchk(WF, [redefinition, redef_type, kind_redefinition, ret_only]) -> Ns = []", "memberchk(WF, ['$never']) -> Ns = []", ['hdrerr2.cpp'], "a name defined twice is poison"),
 ('J17', R, "cpp_rc_fix_word(addr(_), B, R, '; remove &') :- cpp_rc_pointee(B, R), !.\n", "", ['cands1.cpp'], "clang's fix of an address"),
 ('J18', R, "K1 == ref -> I1 = [] ; I1 = [c(class, copy, false)] )", "K1 == ref -> I1 = [c(class, copy, false)] ; I1 = [c(class, copy, false)] )", ['cands2.cpp'], "an implicit copy constructor beside the program's own"),
 ('J19', 'library/ccl_driver.pl', "dr_emit_key(F, w(err(_, _), Q, L), K) :- !, dr_pos_key(F, Q, L, K0), append(K0, [1], K).", "dr_emit_key(F, w(err(_, _), Q, L), K) :- !, dr_pos_key(F, Q, L, K).", ['../A/pa2.c', 'ppline1.c'], "an error before a macro's word of its line"),
 ('J20', R, "ir_rc_of_header(I) :- (", "ir_rc_of_header(I) :- fail, (", ['hdrerr1.c'], "a header's lines taken for the file's"),
 ('J21', R, "ir_rc_order(Ws, Ws1) :- findall(", "ir_rc_order(Ws, Ws1) :- fail, findall(", ['hdrerr1.c'], "a header's words where they were met"),
]
COPIES = [c for c in COPIES if c[4]]
