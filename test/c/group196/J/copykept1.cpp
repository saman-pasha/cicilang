// the values that a return, an argument and a throw move or elide where the copy is deleted or private (1.6.214)
#include <cstdio>
#include <memory>
#include <string>
struct M { int v; M(int k) : v(k) { } M(M &&o) : v(o.v + 100) { o.v = 0; } M(const M &) = delete; ~M() { } };
struct D { int v; D(int k) : v(k) { } D(D &&) = default; D(const D &) = delete; };
struct P { int v; };
class Q { Q(const Q &o) : v(o.v) { } public: int v; Q(int k) : v(k) { } friend Q fr(const Q &q); static Q st(const Q &q) { return q; } };
Q fr(const Q &q) { return q; }
M m1() { M m(1); return m; }
M m2(M p) { return p; }
M m3(bool b) { M x(3), y(4); if (b) return x; return y; }
M m4() { return M(5); }
M m5(M &r) { return std::move(r); }
D d1() { D d(6); return d; }
D d2(D d) { return d; }
P p1(P &p) { return p; }
struct B { int b; }; struct E : B { int e; };
B sl(E &e) { return e; }
std::unique_ptr<int> u1() { std::unique_ptr<int> u(new int(7)); return u; }
int take(M m) { return m.v; }
int takeu(std::unique_ptr<int> u) { return *u; }
template <class T> T id(T t) { return t; }
struct H { M m; H(int k) : m(k) { } };
H h1() { H h(8); return h; }
int main() {
  M a(10);
  E e; e.b = 9; e.e = 1;
  P p{11};
  printf("%d %d %d %d\n", m1().v, m2(M(2)).v, m3(true).v % 100, m4().v);
  printf("%d %d %d\n", m5(a).v, d1().v, d2(D(7)).v);
  printf("%d %d %d %d\n", p1(p).v, sl(e).b, *u1(), take(std::move(a)));
  printf("%d %d %d %d\n", takeu(u1()), id(M(3)).v, h1().m.v, id(std::string("abc")).size() == 3);
  printf("%d %d\n", fr(Q(4)).v, Q::st(Q(5)).v);
  try { throw M(12); } catch (M &m) { printf("%d\n", m.v); }
  try { M t(13); throw t; } catch (M &m) { printf("%d\n", m.v); }
  return 0;
}
