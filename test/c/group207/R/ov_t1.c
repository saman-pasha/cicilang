__attribute__((target("avx2"), always_inline)) inline static int f(int a) { return a; }
__attribute__((target("avx2"))) int g(int a) { return f(a); }
