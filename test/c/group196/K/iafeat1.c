typedef int v8 __attribute__((vector_size(32)));
v8 ext(v8 a, v8 b);
static v8 in(v8 a) { return a + a; }
__attribute__((target("avx"))) v8 wide(int k, v8 a) { return a + k; }
int f(v8 *p) { v8 a = ext(*p, *p); a = in(a); a = wide(3, a); return a[0]; }
static inline __attribute__((always_inline, target("avx2,bmi"))) int fast(int x) { return x + 1; }
__attribute__((target("avx2"))) int g(int x) { return fast(x); }
int h(int x) { return fast(x) + __builtin_ia32_pext_si(x, 3); }
