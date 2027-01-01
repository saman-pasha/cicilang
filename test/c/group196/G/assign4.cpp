#include <cstdio>
struct M { int a; M(int k = 0) : a(k) {} M(const M &o) : a(o.a + 10) {} M &operator=(const M &o) { a = o.a + 1; return *this; } };
struct I { M m; int b; }; struct P { I i; I arr[2]; }; struct R { M u; M v[2][2]; }; template <class T, int N> struct A { T t[N]; };
int main() { P p, q; q.arr[1].m.a = 5; p = q; std::printf("%d\n", p.arr[1].m.a); R r, s; s.v[1][0].a = 2; r = s; std::printf("%d\n", r.v[1][0].a); A<M, 3> a, b; b.t[2].a = 4; a = b; std::printf("%d\n", a.t[2].a); auto l = [b]() mutable { return b.t[2].a; }; std::printf("%d\n", l()); }
