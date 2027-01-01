#include <cstdio>
struct A { A() = default; A(int, int) { puts("2"); } int k = 3; };
struct B { B(const B &) = delete; B(B &&) = default; B(int k) : k(k) {} int k; };
struct C { C(int) = delete; C(double d) : v(d) {} double v; };
struct D { A a; B b; D() : a(), b(4) {} };
int main() {
  A a; A a2(1, 2); B b(5); B c(static_cast<B &&>(b)); C d(2.5); D e;
  std::printf("%d %d %d %g %d %d\n", a.k, a2.k, c.k, d.v, e.a.k, e.b.k);
  return 0;
}
