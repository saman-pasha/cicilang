COPIES = [
 ('M1', 'library/ccl_cpp_init.pl', "\\+ cpp_set_c_fit(F, T), !,", '!,', ['clink1.cpp', 'clink5.cpp', 'clink8.cpp'], "a set's function of C linkage chosen by its target"),
 ('M2', 'library/ccl_cpp_overload.pl', 'cpp_inc_side(P, inc(_)) -> true ;', '', ['incptr2.cpp', 'incptr3.cpp'], 'a pointer to a class declared alone as an argument'),
 ('M3', 'library/ccl_cpp_stmt.pl', 'cpp_auto_result(T), !, cpp_auto_ref_const(index(R, int(0)), T1, T2).', 'fail.', ['rangeconst1.cpp', 'lamcopy2.cpp'], 'an auto reference over the array member of a const object'),
 ('M4', 'library/ccl_cpp_stmt.pl', 'cpp_own_t(T, T1), cpp_own_class_value(T1, E).', 'cpp_own_class_value(T, E).', ['nslack3.cpp'], "a namespace's template beside the file's class of its name, in an object's braces"),
 ('M5', 'library/ccl_cpp_stmt.pl', 'cpp_own_class_value(T, E) :- catch(once(ccl_resolve_type(T, T0)), _, fail), T0 = base(_, [struct(N, _)]), (', 'cpp_own_class_value(T, E) :- catch(once(ccl_resolve_type(T, base(_, [struct(N, _)]))), _, fail), (', ['enumlist2.cpp'], "an enumeration's braces are a scalar's"),
]
