typedef int V8 __attribute__((vector_size(32)));
typedef int V16 __attribute__((vector_size(64)));
struct S { V8 a; };
extern V8 g(V8 a);
void h(V8 a, V8 b);
V8 d(void) { V8 z = {0}; return z; }
static V8 st(V8 a) { return a; }
void k(V8 *p, V16 *q) { *p = g(*p); h(*p, *p); *p = d(); *p = st(*p); }
V16 e(V16 x) { return x; }
struct S f(struct S s) { return s; }
int va(int n, ...);
void m(V8 *p) { va(1, *p); }
void w(V16 *q) { *q = e(*q); }
