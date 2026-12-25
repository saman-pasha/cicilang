COPIES = [
 ('M1', 'library/ccl_cpp_init.pl', "\\+ cpp_set_c_fit(F, T), !,", '!,', ['clink1.cpp', 'clink5.cpp', 'clink8.cpp'], "a set's function of C linkage chosen by its target"),
 ('M2', 'library/ccl_cpp_overload.pl', 'cpp_inc_side(P, inc(_)) -> true ;', '', ['incptr2.cpp', 'incptr3.cpp'], 'a pointer to a class declared alone as an argument'),
 ('M3', 'library/ccl_cpp_stmt.pl', 'cpp_auto_result(T), !, cpp_auto_ref_const(index(R, int(0)), T1, T2).', 'fail.', ['rangeconst1.cpp', 'lamcopy2.cpp'], 'an auto reference over the array member of a const object'),
 ('M4', 'library/ccl_cpp_stmt.pl', 'cpp_own_t(T, T1), cpp_own_class_value(T1, E).', 'cpp_own_class_value(T, E).', ['nslack3.cpp'], "a namespace's template beside the file's class of its name, in an object's braces"),
 ('M5', 'library/ccl_cpp_stmt.pl', 'cpp_own_class_value(T, E) :- catch(once(ccl_resolve_type(T, T0)), _, fail), T0 = base(_, [struct(N, _)]), (', 'cpp_own_class_value(T, E) :- catch(once(ccl_resolve_type(T, base(_, [struct(N, _)]))), _, fail), (', ['enumlist2.cpp'], "an enumeration's braces are a scalar's"),
 ('M6', 'library/ccl_cpp_stmt.pl', "cpp_auto_init_of(T0, I, IT) :- \\+ T0 = ref(_, _), \\+ T0 = rref(_, _), nb_getval('$cpp_in_lib', no),", "cpp_auto_init_of(T0, I, IT) :- fail, \\+ T0 = ref(_, _), \\+ T0 = rref(_, _), nb_getval('$cpp_in_lib', no),", ['test/c/group207/R/autoconst1.cpp', 'test/c/group207/R/autoconst2.cpp'], "an auto over a const object's place"),
 ('M7', 'library/ccl_syntax.pl', "( ccl_auto_nested(D0a) ; R \\== ref, ccl_auto_place(E) )", "ccl_auto_nested(D0a)", ['test/c/group207/R/autoconst1.cpp'], "such an auto left to the desugaring by the reader"),
 ('M8', 'library/ccl_cpp_init.pl', "Op == ('-'), \\+ cpp_const_diff(Y) )", "Op == ('-') )", ['test/c/group207/R/constdiff.cpp'], "the difference of two places of a const object"),
 ('M9', 'library/ccl_cpp_deduce.pl', "\\+ ( X = base(_, [typedef(scoped(_, Nd))]), atom(Nd) ),", "", ['test/c/group207/R/nullnondeduced.cpp'], "a null pointer constant for typename T::type *"),
 ('M10', 'library/ccl_cpp_overload.pl', "\\+ ( Mode == copy, memberchk(explicit, QT) )", "true", ['test/c/group207/R/explicittmpl.cpp'], "a class whose constructor templates are explicit, copied"),
 ('M11', 'library/ccl_cpp_library.pl', "'$cpp_inst'(C, inst(K, [CT|_])), memberchk(K, [basic_string, basic_string_view]), catch(ccl_resolve_type(CT, base(_, [char])), _, fail),", "'$cpp_inst'(C, inst(K, _)), memberchk(K, [basic_string, basic_string_view]),", ['test/c/group196/C/libnd4.cpp'], "a wide string takes no char text"),
]
