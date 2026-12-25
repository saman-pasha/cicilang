// the best overload by the nearest base, at one argument and at several: each call has one, as clang++ takes it
#include <cstdio>
struct A {}; struct B : A {}; struct C : B {}; struct D : C {}; struct X { int x; }; struct M : X, C {};
struct V { int v; V(D) : v(7) {} V(X) : v(8) {} }; struct W { operator V() const { return V(X()); } };
struct P0 { int p; }; struct P1 : P0 { int q; }; struct P2 : P1 { int r; };
int a(A, int) { return 1; } int a(B, int) { return 2; } int a(A, long) { return 3; }
int b(A, long) { return 1; } int b(B, int) { return 2; } int b(C, int) { return 3; }
int c(const A &, int) { return 1; } int c(const B &, int) { return 2; } int c(const C &, char) { return 3; }
int d(A *, int) { return 1; } int d(B *, int) { return 2; } int d(void *, int) { return 3; } int d(const void *, long) { return 4; }
int e(P0, P1) { return 1; } int e(P1, P1) { return 2; } int e(P1, P2) { return 3; }
int f(const P0 &, const P0 &) { return 1; } int f(const P1 &, const P0 &) { return 2; } int f(const P0 *, const P0 *) { return 3; } int f(const P1 *, const P0 *) { return 4; }
int g(X, double) { return 1; } int g(C, double) { return 2; } int g(M, double) { return 3; }
int h(A, B, C) { return 1; } int h(B, B, C) { return 2; } int h(C, B, C) { return 3; }
struct S { int k; S(A, int) : k(1) {} S(B, int) : k(2) {} S(C, int, int = 0) : k(3) {}
    int m(P0 &, long) { return 1; } int m(P1 &, long) { return 2; } int m(const P1 &, long) const { return 3; } static int s(P0 *, int) { return 4; } static int s(P1 *, int) { return 5; } };
int u(A, int) { return 1; } int u(V, int) { return 2; } int u2(V, long) { return 1; } int u2(B, long) { return 2; } int u3(const V &, C) { return 1; } int u3(const V &, A) { return 2; }
int w(const P0 &, long) { return 1; } int w(P1, long) { return 2; }
template <class T> int go(T t) { return a(t, 1) * 10 + b(t, 1); }
template <class T> int pick(const T &, A) { return 1; } template <class T> int pick(const T &, B) { return 2; }
int main() { A x0; B x1; C x2; D x3; M x4; P0 p0 = {1}; P1 p1; p1.p = 1; p1.q = 2; P2 p2; p2.p = 1; p2.q = 2; p2.r = 3; const P2 cp2 = p2;
    printf("%d %d %d %d %d %d\n", a(x0, 1), a(x1, 1), a(x2, 1), a(x3, 1), a(x4, 1), a(x0, 1L));
    printf("%d %d %d %d\n", b(x1, 1), b(x2, 1), b(x3, 1), b(D(), 1));
    printf("%d %d %d %d\n", c(x0, 1), c(x1, 1), c(x3, 'c'), c(B(), 1));
    printf("%d %d %d %d\n", d(&x0, 1), d(&x3, 1), d(&p0, 1), d(&x4, 1));
    printf("%d %d %d\n", e(p1, p1), e(p2, p2), e(p1, p2));
    printf("%d %d %d %d\n", f(p0, p0), f(p2, p2), f(&p0, &p2), f(&p2, &p2));
    printf("%d %d\n", g(x4, 1), g(x3, 1.5f));
    printf("%d %d %d\n", h(x0, x1, x2), h(x1, x2, x3), h(x3, x3, x3));
    printf("%d %d %d\n", S(x0, 1).k, S(x3, 1).k, S(x1, 1).k);
    printf("%d %d %d %d %d %d\n", u(x3, 1), u(X(), 1), u(W(), 1), u2(x3, 1), u3(W(), x3), w(p2, 1));
    S s(x0, 1); const S cs(x0, 1); printf("%d %d %d %d %d\n", s.m(p0, 1), s.m(p2, 1), cs.m(p2, 1), S::s(&p0, 1), s.s(&p2, 'c'));
    printf("%d %d %d %d\n", go(x1), go(x3), pick(1, x0), pick(1, x3)); return cp2.r - 3; }
