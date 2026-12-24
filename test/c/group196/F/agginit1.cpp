#include <cstdio>
struct D { int v; ~D() { printf("-%d ", v); } };
struct B { int x; int y = 4; };
struct P { D a; int k; };
struct S { int a, b; };
struct C1 : B { C1() : B{3} {} C1(int) : B{3, 5} {} C1(char) : B{} {} };
struct C2 : P { C2() : P{D{3}} {} C2(int) : P{D{4}, 5} {} C2(char) : P{{6}, 7} {} };
struct C3 : S { C3() : S{3} {} C3(int) : S{3, 5} {} C3(char) : S{} {} C3(S s) : S{s} {} };
template <class T> struct T1 : T { T n; T1(int k) : T{k, 8}, n{k} {} T1(char) : T{}, n{4, 2} {} template <class... A> T1(long, A... a) : T{a...}, n{a...} {} };
int main() { C1 a, b(1), c('c'); printf("%d %d %d %d %d %d\n", a.x, a.y, b.x, b.y, c.x, c.y); { C2 a; printf("%d ", a.k); C2 b(1); printf("%d ", b.k); C2 c('c'); printf("%d ", c.k); } printf("\n");
  C3 d, e(1), f('c'), g(S{8, 9}); printf("%d %d %d %d %d %d %d %d\n", d.a, d.b, e.a, e.b, f.a, f.b, g.a, g.b);
  T1<S> t(6), u('c'), v(1L, 2, 3); printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", t.a, t.b, t.n.a, t.n.b, u.a, u.b, u.n.a, u.n.b, v.a, v.b, v.n.a, v.n.b);
  T1<B> w(6), x('c'), y(1L, 2, 3); printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", w.x, w.y, w.n.x, w.n.y, x.x, x.y, x.n.x, x.n.y, y.x, y.y, y.n.x, y.n.y); }
