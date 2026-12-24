/* cicilang 1.6.214: ... an atomic operation's place, and other builtins' operands */
struct S { int a; } s; double d; int k; _Atomic int at; struct P { int a, b, c; } *pp;
int f1(void) { return __atomic_load_n(&s, 0); }
int f2(void) { return __sync_fetch_and_add(&d, 1); }
int f3(void) { return __c11_atomic_load(&k, 0); }
int f4(void) { return __atomic_load_n(k, 0); }
int f5(void) { return __atomic_is_lock_free(4, 0) + __c11_atomic_is_lock_free(4) + __atomic_always_lock_free(k, 0); }
int f6(void) { return __atomic_fetch_and(&d, 1, 0); }
int f7(void) { return __atomic_fetch_add(&pp, 1, 0) == 0; }
int f8(void) { return __builtin_add_overflow(1, 2, k); }
int f9(void) { return __builtin_add_overflow(1, d, &k); }
int f10(void) { return __builtin_popcountg(d); }
int f11(void) { return __builtin_clzg(k); }
int f12(void) { return __builtin_choose_expr(k, 1, 2) + nowhere; }
int f14(void) { return __builtin_offsetof(struct S, b); }
int f15(void) { return __builtin_offsetof(int, b); }
int f16(void) { return __builtin_bswap32(s); }
int f17(void) { return __builtin_va_arg(k, int); }
int f19(void) { return __builtin_constant_p(k, 1); }
int f21(void) { return __builtin_isgreater(k, 1); }
