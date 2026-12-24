type_bx([T], base([], [typedef(N)]), Items) :- ccl_instance_name(bx, [T], N),
    ccl_c_items("typedef struct @N { @T a; } @N; int @{N}_made = 50; @T @{N}_get(const @N *v) { @{N}_made++; return v->a + 100; }", ['N' = name(N), 'T' = type(T)], Items).
