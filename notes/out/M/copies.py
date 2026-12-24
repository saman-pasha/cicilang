COPIES = [
 ('M1', 'library/ccl_cpp_init.pl', "\\+ cpp_set_c_fit(F, T), !,", '!,', ['clink1.cpp', 'clink5.cpp', 'clink8.cpp'], "a set's function of C linkage chosen by its target"),
 ('M2', 'library/ccl_cpp_overload.pl', 'cpp_inc_side(P, inc(_)) -> true ;', '', ['incptr2.cpp', 'incptr3.cpp'], 'a pointer to a class declared alone as an argument'),
 ('M3', 'library/ccl_cpp_stmt.pl', 'cpp_auto_result(T), !, cpp_auto_ref_const(index(R, int(0)), T1, T2).', 'fail.', ['rangeconst1.cpp', 'lamcopy2.cpp'], 'an auto reference over the array member of a const object'),
 ('M4', 'library/ccl_ir.pl', '\\+ ck_library_fn(N), \\+ ( ir_ut_own_item(', '\\+ ( ir_ut_own_item(', ['libstatic2.c', 'libredefok.c'], "a library header's static function declared again"),
 ('M5', 'library/ccl_syntax.pl', 'E0 = float(_), T == base([], [float]), ccl_lang(c) -> E = cast(T, E0) ;', '', ['folds.c'], 'a written (float)2.0 in a bound'),
]
