__attribute__((target("avx2"))) int f(void) { return 2; }
__attribute__((target("sse4.2"))) int f(void) { return 1; }

int g(void) { return 1 + f(); }
