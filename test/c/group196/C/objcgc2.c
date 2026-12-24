__attribute__((objc_gc(weak))) int a, b, *c, d;
struct S { __attribute__((objc_gc(weak))) int a, *b, c, *d; int *__attribute__((objc_gc(weak))) e, *f; int *g __attribute__((objc_gc(weak))), h __attribute__((objc_gc(weak))); };
int f(void) { __attribute__((objc_gc(weak))) int a = 0, *b = 0, *c = 0; return a + (b == c); }
