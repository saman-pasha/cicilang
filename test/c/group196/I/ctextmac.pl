nul(P, S) :- ccl_c_stmts("{ @p = NULL; }", [p = expr(P)], S).
low(P, S) :- ccl_c_stmts("{ @p = INT_MIN; errno = EINVAL; }", [p = expr(P)], S).
mine(P, S) :- ccl_c_stmts("{ int len = 1; @p = MINE(4, len); }", [p = expr(P)], S).
twice(S) --> [unread(B)], { ccl_c_stmts("{ { @b; } { @b; } }", [b = unread(B)], S) }.
type_ar([T, int(K)], base([], [typedef(N)]), Items) :- ccl_instance_name(ar, [T, K], N), atom_number(KA, K),
    ccl_c_items("typedef struct @N { @T a[@k]; } @N;", ['N' = name(N), 'T' = type(T), k = name(KA)], Items).
