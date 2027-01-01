long *g(int); int *g(char);
struct S { long *f(int); int *f(char); template <class T> T *t(T); static long *st(); long *m; };
namespace n { long *q; }
int a[4]; long l[4];
void f1(int *p) { auto r = &l[1]; bool e = p == r; }
void f2(int *p, long *q) { auto r = q + 1; auto d = p - r; }
void f3(int *p) { auto t = *&l; bool g = p < t; }
void f4(int *p) { auto u = 1 ? l : l + 1; bool h = p != u; }
void f5(int *p) { auto r = g(1); auto d = p - r; }
void f6(int *p, S s) { auto r = s.f(1); auto d = p - r; }
void f7(int *p, S s) { auto r = s.t(3L); auto d = p - r; }
void f8(int *p) { auto r = S::st(); bool d = p == r; }
void f9(int *p) { auto r = (p, n::q); bool d = p == r; }
void f10(int *p, long *q) { auto r = q++; bool d = p == r; }
