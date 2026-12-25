struct P { int q; };
struct A { A(int a); A(const char *s, int n = 1); void m(int a); void m(const char *b, int); void m(P p) const; int g(P); int h(int *); static int st(P); static int st(int, int); };
void A::m(const char *x1, int x2) { m(P(), 1); } int A::g(P gp) { return 1; }
void A::m(int x3) { m(1, 2, 3); }
A::A(const char *s1, int n1) { }
void f(A a, const A c, P p) { a.m(p, p); a.m(p, p, p); c.m(1); A b(p); A d(1, 2, 3); A e; a.g(1); a.h(1.5); A::st("a"); A::st(p, p); }
A::A(int a1) { } void A::m(P x4) const { } int A::h(int *hp) { return 1; } int A::st(P sp) { return 1; }
void g(A a, const A c, P p) { a.m(p, p); a.m(p, p, p); c.m(1); A b(p); A d(1, 2, 3); A e; a.g(1); a.h(1.5); A::st("a"); A::st(p, p); A i = p; A j = {p}; A k{1.5}; new A(p); A(p, 1); }
namespace n { struct Q { int r(int); Q(int); }; } int n::Q::r(int rr) { return 1; } n::Q::Q(int qq) { } namespace n { struct Z { void z(int); }; void Z::z(int zz) { } } int k(n::Q q, n::Z z) { n::Q u; z.z(); return q.r(); }
struct O { struct I { void i(int); I(int, int); }; }; void O::I::i(int ii) { } O::I::I(int i1, int i2) { } void l(O::I x) { x.i(); O::I y; O::I w(1); }
