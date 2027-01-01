// default member initializers and mem-initializers: lists of elements that construct and are destroyed
#include <cstdio>
#include <initializer_list>
static int live = 0;
struct S { int k; S(int a) : k(a) { ++live; } S(const S &o) : k(o.k) { ++live; } ~S() { k = -7; --live; } };
struct V { int n = 0, t = 0; V(std::initializer_list<S> l) { for (const S &s : l) { ++n; t = t * 10 + s.k; } } V(int, int) : n(-1) {} ~V() { std::printf("~V %d %d\n", t, live); } };
struct A { V v{1, 2}; };
struct B { V v; B() : v{3, 4, S(5)} {} };
struct C : V { C(int x) : V{x, 6} {} };
struct D : V { D() : D{7} {} D(std::initializer_list<S> l) : V{l} { std::printf("D %d\n", (int)l.size()); } };
struct E { V v[2]; E() : v{{1, 2}, {3}} {} };
int main() { { A a; std::printf("a %d\n", live); B b; std::printf("b %d\n", live); C c(9); D d; std::printf("%d %d %d %d\n", a.v.t, b.v.t, c.t, d.t); E e; std::printf("%d %d\n", e.v[0].t, e.v[1].t); } std::printf("%d\n", live); return 0; }
