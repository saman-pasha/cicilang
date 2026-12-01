// reference members that their mem-initializers bind to an object, which the rules of a list and a cast for a reference member keep (1.6.92)
#include <cstdio>
struct A { int &c; A(int &x) : c(x) {} };
struct B { int &c; B(int &x) : c{x} {} };
struct C { const int &c; C(const int &x) : c{x} {} };
struct D { int &&c; D(int &&x) : c(static_cast<int &&>(x)) {} };
struct E { const int &c; E(const int &x) : c((x)) {} };
struct F { int v = 4; const int &c; F() : c{v} {} };
int main() {
  int a = 1, b = 2, d = 5; const int k = 3;
  A x(a); B y(b); C z(k); D w(static_cast<int &&>(d)); E e(k); F f;
  x.c += 10; y.c += 20;
  std::printf("%d %d %d %d %d %d %d %d\n", a, b, z.c, w.c, e.c, f.c, x.c, y.c);
  return 0;
}
