#include <utility>
extern "C" int printf(const char *, ...);
namespace q1 {
struct P { int k; P(int x) : k(x) {} P(const P &) = default; P &operator=(const P &o) { k = o.k + 1; printf("Pc "); return *this; } P &operator=(P &&o) { k = o.k + 2; printf("Pm "); return *this; } };
struct A { P p; A(int x) : p(x) {} A(const A &) = default; A &operator=(const A &) = default; A &operator=(int x) { p.k = x; printf("Ai "); return *this; } };
struct B { P p; B(int x) : p(x) {} B(const B &) = default; B &operator=(const B &) = default; B &operator=(B &&) = default; template <class T> B &operator=(T *t) { p.k = *t; printf("Bt "); return *this; } };
struct C { P p; C(int x) : p(x) {} C(const C &) = default; C &operator=(C &) = default; C &operator=(long x) { p.k = (int)x; printf("Cl "); return *this; } };
struct N { const int c = 1; P p; N(int x) : p(x) {} N(const N &) = default; N &operator=(const N &o) { p = o.p; printf("Nc "); return *this; } N &operator=(N &&) = default; };
struct D { D() = default; D(const D &) {} D &operator=(const D &) { printf("Dc "); return *this; } D(D &&) = default; D &operator=(D &&) = default; }; struct F { D d; P p{1}; };
int m() { A a(1), a2(2); a = a2; a = std::move(a2); a = 5; a = A(3); printf("%d\n", a.p.k); B b(1), b2(2); int q = 9; b = b2; b = std::move(b2); b = &q; b = B(4); b = 6; printf("%d\n", b.p.k); C c(1), c2(2); c = c2; c = 7L; printf("%d\n", c.p.k);
  N n(1), n2(2); n = n2; n = std::move(n2); n = N(3); printf("%d\n", n.p.k); F f, f2; f = f2; f = std::move(f2); f = F(); printf("%d\n", f.p.k); return 0; }
}
namespace q2 {
struct P { int k; P(int x) : k(x) {} P(const P &) = default; P &operator=(const P &o) { k = o.k + 1; printf("Pc "); return *this; } P &operator=(P &&o) { k = o.k + 2; printf("Pm "); return *this; } };
struct B { P p; B(int x) : p(x) {} };
struct C { P p; C(int x) : p(x) {} C &operator=(const char *) { printf("Cc "); return *this; } };
struct D { P p; D(int x) : p(x) {} D(const D &) = default; D &operator=(const D &) = default; D &operator=(D &&) = default; };
struct Cv { operator D() const { return D(8); } };
int m() { B b(1); b = 6; printf("%d\n", b.p.k); C c(1); c = 6; printf("%d\n", c.p.k); D d(1); d = 6; printf("%d\n", d.p.k); Cv v; d = v; printf("%d\n", d.p.k); return 0; }
}
namespace q3 {
struct A { int m; A(int x) : m(x) {} A(const A &o) : m(o.m) {} A(A &&) = default; A &operator=(const A &o) { m = o.m; printf("Aca "); return *this; } A &operator=(A &&) = default; };
struct C : A { using A::A; using A::operator=; C(const C &) = default; C(C &&) = default; C &operator=(const C &) = default; C &operator=(C &&) = default; };
int m() { C x(1), y(2); x = y; printf("| "); x = std::move(y); printf("| "); x = C(5); printf("%d\n", x.m); return 0; }
}
namespace q4 {
struct A { int m; A(int x) : m(x) {} A(const A &o) : m(o.m) {} A(A &&) = default; A &operator=(const A &o) { m = o.m; printf("Aca "); return *this; } A &operator=(A &&) = default; A &operator=(int k) { m = k; printf("Ai "); return *this; } };
struct C : A { using A::A; using A::operator=; };
int m() { C x(1), y(2); x = y; printf("| "); x = std::move(y); printf("| "); x = C(5); x = 7; A a(9); x = a; printf("%d\n", x.m); return 0; }
}
namespace q5 {
struct A { int m; A(int x) : m(x) {} A(const A &o) : m(o.m) {} A(A &&) = default; A &operator=(const A &o) { m = o.m; printf("Aca "); return *this; } A &operator=(A &&) = default; };
struct D { A a; D(int x) : a(x) {} }; struct E : A { E(int x) : A(x) {} };
int m() { A x(1), y(2); x = y; printf("| "); x = std::move(y); printf("| "); x = A(5); printf("%d\n", x.m); D d(1), e(2); d = e; printf("| "); d = std::move(e); printf("| "); d = D(5); printf("%d\n", d.a.m);
  E f(1), g(2); f = g; printf("| "); f = std::move(g); printf("| "); f = E(5); printf("%d\n", f.m); A arr[2] = {1, 2}, ar2[2] = {3, 4}; arr[0] = std::move(ar2[1]); printf("%d\n", arr[0].m); return 0; }
}
int main() { q1::m(); q2::m(); q3::m(); q4::m(); q5::m(); return 0; }
