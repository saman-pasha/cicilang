D = 'library/ccl_cpp_deduce.pl'; X = 'library/ccl_cpp_expr.pl'; S = 'library/ccl_cpp_stmt.pl'; V = 'library/ccl_cpp_overload.pl'; T = 'library/ccl_cpp_template.pl'; N = 'library/ccl_cpp_concept.pl'; F = 'library/ccl_infer.pl'; Y = 'library/ccl_syntax.pl'; I = 'library/ccl_ir.pl'; K = 'library/ccl_check.pl'; B = 'library/ccl_cpp_library.pl'; G = 'test/c/group207/R/'
def g(*a): return [G + n for n in a]
COPIES = [
 ('Y2-1', S, "cpp_ret_arm_now(E) :- nb_current(", "cpp_ret_arm_now(E) :- fail, nb_current(", g('lambdaarms.cpp'), "a returned conditional's arms are each asked as a return of their own"),
 ('Y2-2', N, "; ccl_is_arith(R) ; R = arr(_, _) )", "; ccl_is_arith(R) )", g('arrmove.cpp'), "an array's move is the array as an lvalue"),
 ('Y2-3', V, "cpp_category_mismatch(ref(Q, T), A) :- T = arr(_, _), ", "cpp_category_mismatch(ref(Q, T), A) :- fail, T = arr(_, _), ", g('arrmove2.cpp'), "an array's xvalue binds a non-const lvalue reference"),
 ('Y2-4', 'library/ccl_cpp_library.pl', 'V \\== misfit, \\+ cpp_category_mismatch(PT0, A).', 'V \\== misfit.', g('arrmove.cpp'), "an exact array is taken whatever its value category"),
 ('Y2-5', X, "( cpp_xvalue_array(A1, A2) -> ", "( fail, cpp_xvalue_array(A1, A2) -> ", g('arrmove.cpp'), "a subscript asks the cast and not its array"),
 ('Y2-6', S, "for_each(L, D, call(scoped([std], move), [R]), S), Out) :- ", "for_each(L, D, call(scoped([std], move), [R]), S), Out) :- fail, ", g('arrmove.cpp'), "a range-for over an array's move is no array's"),
 ('Y2-7', 'library/ccl_cpp_deduce.pl', '; cpp_deeper_base(AT, Want, N1, SubArgs), \\+ cpp_targs_pinned(Sub, SubArgs, TPs, B0) -> Lb = no, cpp_converted )', '; fail )', g('tagbase.cpp', 'tagbase2.cpp'), "an instance of other arguments is asked for no base"),
 ('Y2-8', D, "; '$cpp_inst'(X, inst(N1, As1)), X \\== C, cpp_deeper_base_(X, Want, N, Args) ).", "; fail ).", g('tagbase.cpp', 'tagbase2.cpp'), "only the first base of the template is asked"),
 ('Y2-10', S, "!, \\+ cpp_explicit_open(C, E), cpp_explicit_true(C, E).", "!, cpp_explicit_true(C, E).", g('explicitopen.cpp'), "an explicit specifier is asked with the template's own parameters free"),
 ('Y2-11', F, "ccl_type_of(addr(id(N)), ptr([], ptr([], E))) :- ", "ccl_type_of(addr(id(N)), ptr([], ptr([], E))) :- fail, ", g('arrparam.cpp', 'arrparam2.cpp'), "an array parameter's address is a pointer to an array"),
 ('Y2-12', Y, "( T = arr(_, _) -> true ; T = base(_, [typedef(_)]), catch(ccl_resolve_type(T, arr(_, _)), _, fail) )", "T = arr(_, _)", g('arrparam.cpp'), "a parameter of a typedef's array is no pointer"),
 ('Y2-13', K, "sub_atom(N, 0, _, _, '__builtin_'), N \\== '__builtin_operator_new', !, fail.", "fail, !, fail.", g('vaend.cpp'), "va_end may throw"),
 ('Y2-14', X, "( W = with_notes(no_matching_call(_), [n(fn(N, L), _)]), catch(cpp_one_called(", "( fail, W = with_notes(no_matching_call(_), [n(fn(N, L), _)]), catch(cpp_one_called(", g('onecalled.cpp', 'onecalled2.cpp'), "a call by a path says the overloads' words"),
 ('Y2-15', 'library/ccl_cpp_stmt.pl', '( cpp_deep_form(X, X1) -> true ; X1 = X ),   % by the function that the call chooses', 'X1 = X,   % by the function that the call chooses', g('fwdlvalue.cpp'), "std::forward of an lvalue's type is a prvalue to its member"),
 ('Y2-16', I, "( ccl_lang(cpp) -> '$cpp_bool_ret'(L) ; true ), ", "", g('mainbool.cpp'), "a folded trait returned from main has the word of a literal"),
 ('Y2-17', T, "cpp_match_one(P2, A, TPs, B0, B1), Later = [P-A|Later1]", "cpp_match_one(P2, A, TPs, B0, B1), Later = Later1", g('aliasparam.cpp'), "an alias's other arguments in a pattern are asked nothing"),
 ('Y2-18', T, "( T1 = base(Q1, S) -> append([Q, Q0, Q1], Q3), sort(Q3, Q2), T2 = base(Q2, S) ; Q == [], Q0 == [], T2 = T1 ), !.", "T1 = base(Q1, S), append([Q, Q0, Q1], Q3), sort(Q3, Q2), T2 = base(Q2, S), !.", g('aliasparam.cpp'), "an alias given a pointer pattern matches nothing"),
 ('Y2-19', T, "cpp_decltype_off(T0, T) :- cpp_storage_off(T0, T1), cpp_attrs_off(T1, T).", "cpp_decltype_off(T0, T) :- cpp_storage_off(T0, T).", g('decltypeattrs.cpp', 'decltypeattrs2.cpp'), "a function's attributes are words of decltype's type"),
 ('Y2-20', N, "cpp_decltype_paren(E1, T00), cpp_decltype_off(T00, T0),", "cpp_decltype_paren(E1, T0),", g('decltypeattrs.cpp'), "a compound requirement's type keeps the function's attributes"),
]
