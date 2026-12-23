# area D's broken copies: (ID, FILE, OLD, NEW, [FIXTURES], WHAT)
I = 'library/ccl_infer.pl'; R = 'library/ccl_ir.pl'; S = 'library/ccl_syntax.pl'; D = 'library/ccl_driver.pl'; C = 'library/ccl_cpp_stmt.pl'; P = 'library/ccl_pp.pl'
COPIES = [
 ('D1', I, "( integer(Y1), Y1 < W -> Y2 = Y1 ; Y2 is W - 1 )", "Y2 = Y1", ['cshift1.c'], "a shift's count held to the width less one"),
 ('D2', I, "( ccl_w_cmp(Y, 0, <) -> ccl_w_neg(Y, Y1), ( Op == '<<' -> Op1 = '>>' ; Op1 = '<<' ) ; Y1 = Y, Op1 = Op ),", "Y1 = Y, Op1 = Op,", ['cshift1.c'], "a negative count is the other shift"),
 ('D3', I, "V1 = V0 ), ( Rel == yes -> V = V1 ; ccl_cv_wrapped(T, V1, V) )", "V1 = V0 ), ( Rel == yes -> V = V1 ; ccl_cv_unsigned(T) -> ccl_cv_wrapped(T, V1, V) ; V = V1 )", ['coverflow1.c', 'cbound1.c'], "a signed sum wrapped at its step"),
 ('D4', I, "ccl_const_eval(sizeof(E), V) :- nb_current('$ccl_cv_ub', none), !, ccl_cv_unwatched(sizeof(E), V).\n", "", ['cbound1.c', 'cbound2.c', 'cxub13.cpp', 'cxub1.cpp'], "sizeof's operand meets no undefined step"),
 ('D5', I, "ccl_const_eval(bin(Op, A, B), V) :- nb_current('$ccl_cv_ub', none), memberchk(Op-Z,", "ccl_const_eval(bin(Op, A, B), V) :- fail, memberchk(Op-Z,", ['cbound1.c', 'cbound2.c', 'cxub13.cpp', 'cxub1.cpp'], "an operand of && that is not evaluated meets no undefined step"),
 ('D6', S, "ccl_ub_fold_at(L, E, S) :- ccl_lang(c),", "ccl_ub_fold_at(L, E, S) :- fail, ccl_lang(c),", ['cbound1.c', 'cbound2.c'], "a bound over an undefined step folds with its note"),
 ('D7', S, "ccl_cpp_ub(E, U) :- ccl_lang(cpp),", "ccl_cpp_ub(E, U) :- fail, ccl_lang(cpp),", ['cxub1.cpp', 'cxub2.cpp'], "C++ refuses a constant over an undefined step"),
 ('D8', S, "ccl_cpp_ub_vars(L, base(Q, _), Ds) :- ccl_lang(cpp), memberchk(constexpr, Q), !,", "ccl_cpp_ub_vars(L, base(Q, _), Ds) :- fail, memberchk(constexpr, Q), !,", ['cxub1.cpp', 'cxub2.cpp', 'cxub3.cpp', 'cxub4.cpp', 'cxub6.cpp', 'cxub7.cpp', 'cxub8.cpp', 'cxub9.cpp', 'cxub11.cpp'], "a constexpr object's initializer over one"),
 ('D9', R, "ir_const_defined(E) :- \\+ ccl_const_ub(E, _).", "ir_const_defined(_).", ['coverflow2.c', 'conv6.c', 'conv7.c', 'cbound2.c'], "a shift's word asks a defined operand"),
 ('D10', R, "ir_ovf_top(_) --> [].", "ir_ovf_top(X) --> ir_ovf_in(X).", ['coverflow2.c'], "an overflow under ! or a conditional at the top says nothing"),
 ('D11', R, "{ ir_us_truth(A, K), ( Op == '&&' -> K =:= 0 ; K =\\= 0 ) } -> [] ;", "{ fail } -> [] ;", ['coverflow2.c'], "an operand that the evaluation does not reach says no overflow"),
 ('D12', R, "ir_neg_warn(E, T0) :- ( catch(ir_neg_overflow(E, T0, _), _, fail)", "ir_neg_warn(E, T0) :- ( catch(( fail, ir_neg_overflow(E, T0, _) ), _, fail)", ['coverflow2.c'], "a unary minus's overflow"),
 ('D13', S, "ccl_ovf_word(E, W) :- ck_sub_term(X, E), memberchk(X, [bin(_, _, _), neg(_)]), !,", "ccl_ovf_word(E, W) :- fail, ck_sub_term(X, E), memberchk(X, [bin(_, _, _), neg(_)]), !,", ['cbound1.c', 'cbound2.c', 'cenum1.c'], "an overflow in a constant that the read folds"),
 ('D14', R, "ir_conv_values(cond(C, A, B), _, Lv, Vs) :- !,", "ir_conv_values(cond(C, A, B), _, Lv, Vs) :- fail, !,", ['conv1.c', 'conv2.c'], "each arm of a conditional is converted"),
 ('D15', R, "ir_conv_values(comma(_, B), _, Lv0, Vs) :- !,", "ir_conv_values(comma(_, B), _, Lv0, Vs) :- fail, !,", ['conv1.c', 'conv2.c', 'conv3.c'], "a comma's right operand is converted"),
 ('D16', R, "( Can == no -> Lv = dead ; Lv = Lv0 )", "Lv = Lv0", ['conv1.c', 'conv2.c', 'conv3.c', 'conv4.c', 'conv5.c', 'conv6.c', 'conv7.c', 'conv8.c'], "an arm that a constant condition leaves"),
 ('D17', R, "\\+ ir_radix_literal(E, V0), Now = now", "Now = now", ['conv1.c', 'conv3.c', 'conv4.c', 'conv5.c', 'conv8.c'], "a hexadecimal literal of the target's width"),
 ('D18', R, "ir_const_conv_word(E, ET, T, W) :- ET \\== unknown, catch(ir_int_fp_conv(E, ET, T, W), _, fail).", "ir_const_conv_word(_, _, _, _) :- fail.", ['conv2.c', 'conv3.c', 'conv4.c', 'conv5.c'], "an integer constant that a float does not hold"),
 ('D19', R, "( H == Q2 -> Q1 = Q ;", "( H == none -> Q1 = Q ;", ['conv2.c', 'conv3.c', 'conv4.c', 'conv5.c'], "rounded down below the half"),
 ('D20', R, "ir_int_fp_operands(Op, A, TA, B, TB) :- (", "ir_int_fp_operands(Op, A, TA, B, TB) :- fail, (", ['conv2.c', 'conv3.c', 'conv4.c', 'conv5.c'], "an integer constant beside a floating operand"),
 ('D21', R, "ir_lit_bool_warn(E) :- ( catch(ir_lit_conv(E, base([], ['_Bool']), W), _, fail)", "ir_lit_bool_warn(E) :- ( catch(( fail, ir_lit_conv(E, base([], ['_Bool']), W) ), _, fail)", ['conv5.c', 'conv6.c', 'conv7.c', 'conv4.c'], "a floating literal as a truth value"),
 ('D22', R, "ir_cmp_bool_fixed(Op, Side, Cst, KC, ET), fail )", "fail )", ['conv6.c', 'conv7.c', 'conv8.c', 'conv6.cpp', 'conv7.cpp', 'conv8.cpp'], "a truth value beside 1"),
 ('D23', R, "ir_case_all(Is, Cs, Def), ( ccl_lang(c) -> reverse(Cs, RCs), forall(( member(c(CL, V, V), RCs), \\+ ir_case_as_wide(Is, CL, V, T0) ),", "ir_case_all(Is, Cs, Def), ( ccl_lang(c) -> reverse(Cs, RCs), forall(( member(c(CL, V, V), RCs) ),", ['conv1.c', 'conv3.c', 'conv4.c', 'conv5.c', 'conv8.c'], "a case as wide as its switch's condition"),
 ('D24', R, "ir_expr_(sizeof_type(ET), N, T, i64) :- catch(ccl_resolve_type(ET, RT), _, fail), RT = arr(_, _), ir_is_vm(RT), !,", "ir_expr_(sizeof_type(ET), N, T, i64) :- fail, catch(ccl_resolve_type(ET, RT), _, fail), RT = arr(_, _), ir_is_vm(RT), !,", ['vlatype1.c', 'vlatype2.c'], "sizeof of a variable length array's type"),
 ('D25', R, "ir_ptr_add(Op, P, PT, I, IT, IL, V) :- ir_elem(PT, E), ir_step_bytes(E, Bytes), !,", "ir_ptr_add(Op, P, PT, I, IT, IL, V) :- fail, ir_elem(PT, E), ir_step_bytes(E, Bytes), !,", ['vlaptr1.c', 'vlaptr2.c'], "p + 1 over a row"),
 ('D26', R, "ir_stmt_(typedef(_, Vs)) :- ccl_lang(c), \\+ \\+ (", "ir_stmt_(typedef(_, Vs)) :- fail, \\+ \\+ (", ['vlatype1.c', 'vlatype2.c', 'vlatype3.c'], "a typedef's bounds are evaluated where it stands"),
 ('D27', R, "ir_expr_(cast(T0, E), V, T, LL) :- ir_vm_raw(T0), !,", "ir_expr_(cast(T0, E), V, T, LL) :- fail, ir_vm_raw(T0), !,", ['vlaptr1.c', 'vlaptr2.c', 'vlaptr3.c', 'vlatype1.c', 'vlatype2.c', 'vlatype3.c'], "a cast to a pointer to a row"),
 ('D28', R, "( ir_step_bytes(E, Sz) -> true ; ir_step_size(E, Sz) )", "ir_step_size(E, Sz)", ['vlaptr1.c', 'vlaptr2.c', 'vlaptr3.c'], "the difference of two such pointers"),
 ('D29', S, "( { ccl_lang(cpp) } -> ccl_cond_expr(N) ; ccl_assign_expr(N) )", "ccl_cond_expr(N)", ['vlabound1.c', 'vlabound2.c', 'vlabound3.c'], "a bound that is an assignment"),
 ('D30', S, "O1 = o(_, X, _, Join), Join \\== apart,", "O1 = o(_, X, _, Join),", ['udl4.cpp', 'udl6.cpp', 'udl5.cpp'], "a name after white space is no suffix"),
 ('D31', S, "ccl_udl_spelled(int(N), Sp, spelled(int(N), A)) :- integer(N),", "ccl_udl_spelled(int(N), Sp, spelled(int(N), A)) :- fail, integer(N),", ['udl1.cpp', 'udl2.cpp', 'udl3.cpp'], "a literal's spelling for a raw operator"),
 ('D32', S, "( I0 >= 1 -> I = I0 ; I = 1 )", "I = 1", ['udl1.cpp', 'udl2.cpp', 'udl3.cpp'], "the line's literal that as many pairs follow"),
 ('D33', S, "( ccl_lang(cpp) -> \\+ ccl_std_at_least(14) ; \\+ ccl_c23_ ), atom_codes(A, Cs), ccl_dq_scan(", "fail, atom_codes(A, Cs), ccl_dq_scan(", ['digsep1.c', 'digsep3.c', 'digsep4.c'], "a digit separator before C23"),
 ('D34', S, "\n    (   ccl_tag_innermost(Es0, N, D, Own, none, t(_, _, K0, F0, L0)), K0 \\== K ->", "\n    (   fail, ccl_tag_innermost(Es0, N, D, Own, none, t(_, _, K0, F0, L0)), K0 \\== K ->", ['tagkind2.c', 'tagkind3.c'], "a tag of one kind named as another"),
 ('D35', S, "( Own == yes -> D1 =:= D ; true )", "true", ['tagkind1.c'], "a block's own tag of another kind"),
 ('D36', S, "( Sto == static, St0 \\== static -> ccl_refuse_noted(", "( fail -> ccl_refuse_noted(", ['stnon1.c', 'stnon2.c'], "static after a declaration that is not"),
 ('D37', S, "ccl_undecl_bounds(T) :- nonvar(T), (", "ccl_undecl_bounds(T) :- fail, (", ['bound1.c', 'bound2.c', 'bound3.c'], "a bound that names nothing"),
 ('D38', S, "\\+ memberchk(K, [offsetof, stmt_expr, init, str, wstr])", "true", ['bound7.c'], "offsetof's designator is no name of the scope's"),
 ('D39', S, "\\+ catch(ccl_tag(I, _), _, fail), ccl_here(F, _), catch(dr_class_declared(F, I, L0), _, fail), !.", "fail, ccl_here(F, _), catch(dr_class_declared(F, I, L0), _, fail), !.", ['incmem1.cpp'], "a member of a class declared only"),
 ('D40', R, "ir_anon_brace_col(F, L, K, C) :- dr_src_line(F, L, Line),", "ir_anon_brace_col(F, L, K, C) :- fail, dr_src_line(F, L, Line),", ['bfanon1.c'], "an unnamed record's key is the one that a brace follows"),
 ('D41', C, "cpp_tuple_tag(T, C) :- catch(ccl_resolve_type(T, base(_, [struct(C, _)])), _, fail), atom(C), C \\== anon.\n", "", ['tuple1.cpp', 'tuple2.cpp', 'tuple6.cpp'], "the tuple protocol over a plain struct"),
 ('D42', C, "cpp_class_of_type(T, C), cpp_member_get(C, 8), !.", "fail, cpp_class_of_type(T, C), cpp_member_get(C, 8), !.", ['tuple3.cpp', 'tuple4.cpp', 'tuple5.cpp', 'tuple2.cpp'], "a member get before the function"),
 ('D43', D, "dr_lex_macro_types(Ts0, Ts1, Ts) :- findall(M-B, (", "dr_lex_macro_types(Ts0, Ts1, Ts) :- findall(M-B, ( fail,", ['lexs8.c', 'lexs9.c', 'lexs10.c', 'lexs23.c', 'lexs25.c', 'lexs26.c'], "a macro's type before a lexical stop"),
 ('D44', D, "Hs), Hs \\== [], !,\n    file_directory_name(File, Dir),", "Hs), fail, !,\n    file_directory_name(File, Dir),", ['lexs8.c', 'lexs9.c', 'lexs10.c', 'lexs25.c'], "a header's type before a lexical stop"),
 ('D45', D, "( ccl_lang(cpp) -> dr_lex_cpp_plain(Ts2, none, Ts) ; Ts = Ts2 )", "Ts = Ts2", ['lexs1.cpp', 'lexs2.cpp', 'lexs3.cpp', 'lexs4.cpp'], "C++'s forms before a lexical stop"),
 ('D46', D, "dr_lex_note([W], F, Ts) :-", "dr_lex_note([W], F, Ts) :- fail,", ['lexs24.c', 'lexs27.c', 'lexs28.c', 'lexs29.c', 'lexs30.c'], "the note of the open bracket"),
 ('D47', D, "dr_lex_open_quote(File, L) :- catch((", "dr_lex_open_quote(File, L) :- catch(( fail,", ['lexs31.c', 'lexs32.c', 'lexs33.c', 'lexs34.c', 'lexs35.c', 'lexs36.c', 'lexs37.c', 'lexs38.c'], "a literal left open"),
 ('D48', D, "dr_refusal_notes(M, _, L) :- nb_current(", "dr_refusal_notes(M, _, L) :- fail, nb_current(", ['tagkind2.c', 'stnon1.c'], "a refusal's notes"),
 ('D49', D, "dr_syn_known_types(Tys0, Tys) :- nb_current(", "dr_syn_known_types(Tys0, Tys) :- fail, nb_current(", ['lexs23.c', 'lexs25.c', 'lexs26.c', 'lexs27.c', 'lexs28.c'], "a header's type to the stopped read"),
 ('D50', S, "ccl_undecl_bound(B) :- ccl_named_in(X, B), X = member(id(O), M),", "ccl_undecl_bound(B) :- fail, X = member(id(O), M),", ['bound2.c', 'bound3.c', 'bound4.c', 'bound5.c', 'bound6.c'], "a bound that names no member"),
]
# each copy's fixtures and the rest of its topic's of the same language (never a lexs*.cpp's 24)
import re as _re
_ALL = '''cbound1.c cbound2.c cenum1.c conv1.c conv1.cpp conv2.c conv2.cpp conv3.c conv3.cpp conv4.c conv4.cpp conv5.c conv5.cpp conv6.c conv6.cpp conv7.c conv7.cpp conv8.c conv8.cpp coverflow1.c coverflow2.c cshift1.c cxub1.cpp cxub11.cpp cxub13.cpp cxub2.cpp cxub3.cpp cxub4.cpp cxub6.cpp cxub7.cpp cxub8.cpp cxub9.cpp digsep1.c digsep3.c digsep4.c tuple1.cpp tuple2.cpp tuple3.cpp tuple4.cpp tuple5.cpp tuple6.cpp udl1.cpp udl2.cpp udl3.cpp udl4.cpp udl5.cpp udl6.cpp vlabound1.c vlabound2.c vlabound3.c vlaptr1.c vlaptr2.c vlaptr3.c vlatype1.c vlatype2.c vlatype3.c'''.split()
def _more(fx):
    k = {(_re.match('[a-z]+', f).group(), f.rsplit('.', 1)[1]) for f in fx}
    return fx + [f for f in _ALL if f not in fx and (_re.match('[a-z]+', f).group(), f.rsplit('.', 1)[1]) in k]
COPIES = [(i, f, o, n, _more(x), w) for i, f, o, n, x, w in COPIES]

# ---- the second part: each copy's fixtures are its topics' whole
import os as _os
_FX = sorted(x for x in _os.listdir('%s/wt/D/test/c/group196/D' % (lambda: 0).__code__.co_filename.rsplit('/out/', 1)[0]) if x.endswith(('.c', '.cpp')))
def _t(*ts): return [x for x in _FX if any(_re.fullmatch(t + r'\d*\.(c|cpp)', x) for t in ts)]
P = 'library/ccl_pp.pl'; I = 'library/ccl_infer.pl'
def _f(o, k=':- '): return o.replace(k, k + 'fail, ', 1)
_N = [
 (R, "ir_uneval_inner(sizeof(E)) :- \\+ ir_uneval_vla(E), ir_dry_asked(E), !,", None, _t('uneval', 'unevalerr'), "the parse's words inside a sizeof's operand"),
 (R, "ir_uneval_inner(sizeof(E)) :- \\+ ir_uneval_vla(E), ck_sub_term(addr(X), E),", None, _t('unevalerr'), "the address of an rvalue in one"),
 (R, "R = error(error(not_lowered(X), _)), ir_constraint(X) -> throw(uneval_error(X)) ; true ).\nir_uneval_inner(_).", "R = error(error(not_lowered(X), _)), ir_constraint(X), fail -> throw(uneval_error(X)) ; true ).\nir_uneval_inner(_).", _t('unevalerr'), "the operand's errors"),
 (R, "ir_uneval_decay(sizeof(E), J, Tot, Form) :- compound(E),", None, _t('uneval'), "an array that decays in one"),
 (S, "ccl_uneval_at(L, E, S) :- compound(E),", None, _t('uneval'), "a bound's, an enumerator's, a case's sizeof"),
 (S, "ccl_typeof_words(L, E, S) :- compound(E),", None, _t('uneval'), "typeof's operand"),
 (S, "ccl_generic_words(C, As, E, L, S) :- ccl_uneval_here(", None, _t('uneval', 'unevalerr'), "a _Generic's operands that are not evaluated"),
 (D, "dr_uneval_shown([tok(p, P, L)|_], St) :- dr_unseq_op(P),", None, _t('unevalmac', 'uneval'), "an operand that a macro writes in part"),
 (S, "ccl_expr_more(A, E) --> ccl_p(','), !, ccl_assign_expr(B), ccl_expr_more(comma(A, B), E).", "ccl_expr_more(A, comma(A, E)) --> ccl_p(','), !, ccl_assign_expr(B), ccl_expr_more(B, E).", _t('commaleft', 'commatype'), "a comma groups to the left"),
 (I, "( ccl_lang(c), catch(ccl_resolve_type(T0, arr(_, _)), _, fail) -> ccl_decay(T0, T) ; T = T0 )", "T = T0", _t('commatype'), "C's comma decays an array"),
 (S, "ccl_chained_cmp(Op, A, B, L, S) :- nonvar(A),", None, _t('chaincmp'), "a chained comparison"),
 (S, "ccl_ext_word(W, L, S, I) :- ( ", "ccl_ext_word(W, L, S, I) :- ( fail, ", _t('extword'), "the declarations' extension words"),
 (S, "ccl_uneval_cpp(E, L, S) :- ( ccl_lang(cpp),", "ccl_uneval_cpp(E, L, S) :- ( fail, ccl_lang(cpp),", _t('unevalcpp'), "C++'s operands with side effects"),
 (S, "\\+ ( ccl_use_in_tmpl, ccl_cpp_unknown_in(E) )", "true", _t('unevalcpp'), "a template's dependent operand says none"),
 (S, "ccl_alignof_mark(Sp, alignof_expr(E), L, S) :- ccl_lang(cpp),", None, _t('alignofgnu', 'unevalcpp'), "C++'s alignof of an expression"),
 (R, "ir_cond_parens(C) :- compound(C),", None, _t('cfgfold'), "the parentheses of a conditional's condition"),
 (R, "ir_ends(S0) :- ( S0 = while(L, C, B),", "ir_ends(S0) :- fail, ( S0 = while(L, C, B),", _t('cfgfold'), "a loop whose condition the CFG knows"),
 (R, "ir_cfg_bool_form(bin(Op, _, _)) :- memberchk(Op,", "ir_cfg_bool_form(bin(Op, _, _)) :- fail, memberchk(Op,", _t('cfgfold'), "C++'s truth values"),
 (R, "ir_us_float(A, F) :- \\+ (", "ir_us_float(A, F) :- fail, \\+ (", _t('cfgfold'), "a comparison of floating literals"),
 (P, "pp_xor_side([line(L, A)|Ls], K, Ts0, Ts, Cs0, Cs) :- atom(A),", None, _t('xorpow'), "a pair's neighbour on another line"),
 (D, "dr_cmp_notes(F, L, K, Ns) :- dr_xtok_file(F, Xs, _),", None, _t('cmpmacro'), "a comparison's macro notes"),
 (D, "dr_seq_same(A, B) :- ( A == B ; ", "dr_seq_same(A, B) :- ( ", _t('seqmac'), "an unsequenced word's argument by its first other use"),
 (R, "ir_inc_fault(E, W) :- compound(E),", None, _t('incuse'), "a pointer to an incomplete record, used"),
 (D, "dr_inc_words(subscript, A, ['subscript of pointer to incomplete type \\'', A, '\\'']).", "dr_inc_words(subscript, A, ['subscript of incomplete type \\'', A, '\\'']).", _t('incuse'), "a subscript's words"),
 (D, "dr_excess_line(F, L, d(Shape, X), R, Later, L1) :- integer(L),", None, _t('excessline'), "an excess item's own line"),
 (R, "ir_ginit_place(N0, Name) :- atom(Name),", None, _t('ginitorder'), "a run-time object's words at its declaration"),
 (R, "ir_warn_move(A, B) :- (", "ir_warn_move(A, B) :- fail, (", _t('ginitorder', 'seqcpp'), "a for's step's words before its body's"),
 (D, "dr_uattr_own(F, Ws) :- nb_current(", None, _t('hdrattr'), "an own header's unknown attributes"),
 (P, "pp_pragma_message(Xs, Ls, L, Out0, Out1) :- pp_paren_next(", None, _t('pragmaop'), "_Pragma's message"),
 (P, "nb_current('$pp_scratch', N), integer(N) -> N1 is N + K,", "nb_current('$pp_scratch', N), integer(N) -> N1 is N + 1 + 0 * K,", _t('pragmaop'), "the scratch space's count"),
 (P, "pp_pragma_other([X1, X2, X3|_], A) :- pp_unwrap(", None, _t('pragmaop'), "-E's pragma in the middle of a line"),
 (R, "ir_unseq_words(S, Ws) :- ( S = part(", "ir_unseq_words(S, Ws) :- fail, ( S = part(", _t('seqcpp'), "C++'s sequence check"),
 (R, "ir_us_order(A, B) :- nb_getval('$us_region', Old), ir_us_alloc(AR), ir_us_alloc(BR),", "ir_us_order(A, B) :- nb_getval('$us_region', Old), AR = Old, BR = Old,", _t('seqcpp'), "C++17's sequenced operands"),
 (S, "ccl_unseq_inits(Ps, Is, L, S0) :- ( Is \\== [],", "ccl_unseq_inits(Ps, Is, L, S0) :- ( fail, Is \\== [],", _t('seqcpp'), "a constructor's initializers"),
 (S, "ccl_notes_before(N) :- ( nb_current(", "ccl_notes_before(N) :- ( fail, nb_current(", _t('seqcpp'), "a lambda's words before its function's"),
 (R, "ir_us_lvalue(E) :- compound(E), ( E = id(_) ;", "ir_us_lvalue(E) :- compound(E), ( fail ;", _t('seqcpp'), "an lvalue's use is no access"),
]
COPIES += [('D%d' % (51 + i), f, o, _f(o) if n is None else n, fx, w) for i, (f, o, n, fx, w) in enumerate(_N)]
