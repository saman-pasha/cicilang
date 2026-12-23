// ... a member template's (1.6.196)
struct V { template <class T> void m(T *p) {} void f() { m(3); } void g(int); template <class T> void g(T *, T *); };
void w1(V *v) { v->m(3); v->g(1, 2); double d = 1; int i = 0; v->g(&d, &i); }
void w2(const V &v) { v.f(); }
