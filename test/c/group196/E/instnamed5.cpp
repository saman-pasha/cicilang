#include <cstdio>
template <class T> struct P { virtual int f() { return 1; } virtual ~P() { } };
template <class T> struct Q : P<T> { int v; Q(int a) : v(a) { } int f() override { return v; } };
template <class T> struct R { T q; int n() { return q.f(); } };
template <class T> struct L { T *h; L *n; };
Q<int> mk(int); int tk(Q<int> q); extern Q<char> eo; using A = Q<long>; typedef Q<short> B; A mk2();
struct Z { R<Q<int>> r; L<Z> l; static Q<char> s; Q<short> m(B b) { return b; } };
struct Node; template <class T> struct Box { T *p; int k; }; struct Node { Box<Node> b; int v; };
Q<char> Z::s{9}; Q<char> eo{8};
Q<int> mk(int a) { return Q<int>(a); } int tk(Q<int> q) { return q.f(); } A mk2() { return A{4}; }
int main() {
  Z z{{mk(3)}, {nullptr, nullptr}}; Node n; n.b.p = &n; n.v = 5; n.b.k = 2;
  std::printf("%d %d %d %d %d %d %d\n", z.r.n(), tk(mk(6)), mk2().f(), eo.f(), Z::s.f(), z.m(B{7}).f(), n.b.p->v);
}
