typedef int v8 __attribute__((vector_size(32)));
__attribute__((target("avx"))) v8 wide(int k, v8 a);
int a(v8 *x) { return wide(1, *x)[0]; }
int b(int x) { return __builtin_ia32_pext_si(x, 3); }
int c(int x) { return __builtin_ia32_pext_si(x, 3); }
