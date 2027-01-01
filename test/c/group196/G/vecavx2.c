// a wide vector's calls: an argument past the parameters, the caller's or the callee's feature alone, after the function's other words (1.6.196)
typedef int V8 __attribute__((vector_size(32)));
typedef int V16 __attribute__((vector_size(64)));
V16 e(V16 x);
V8 e8(V8 x);
void va(int, ...);
__attribute__((target("avx512f"))) void a(V16 *q, V8 *p) { *q = e(*q); *p = e8(*p); va(1, *p, *q); }
__attribute__((target("avx512f"))) V16 g(V16 x);
void b(V16 *q) { int u; *q = g(*q); char c = 300; }
void c(V16 *q, V8 *p) { va(1, *p, *q); *p = e8(e8(*p)); (void) c; }
static V8 st(V8 a) { char c = 300; return a; }
V8 (*fp)(V8);
void d(V8 *p) { *p = st(*p); *p = fp(*p); }
