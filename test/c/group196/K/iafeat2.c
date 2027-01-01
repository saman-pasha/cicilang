static inline __attribute__((always_inline, target("avx2,bmi"))) int fast(int x) { return x + 1; }
int a(int x) { return fast(x) + fast(x); }
int b(int x) { return __builtin_ia32_pext_si(x, 3); }
int c(int x) { return fast(x); }
