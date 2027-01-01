// references bound to members of xvalues (1.6.152; [dcl.init.ref]/5.3, [expr.ref]/6.2): `std::move(a).val' and
// `static_cast<A &&>(a).k' move nothing, and two references to members of one object are two borrows of it
#include <utility>
#include <cstdio>
struct A { double val; int k; };
struct B { A a; };
double use(A a) {
  double &&z = std::move(a).val;
  z += 1.5;
  int &&k = static_cast<A &&>(a).k;
  k += 2;
  B b{{4.0, 5}};
  double &&w = std::move(b).a.val;
  w *= 2;
  int &&j = std::move(a).k;
  return z + k + w + a.val + j;
}
int local() {
  A a{1.0, 3};
  double &&z = std::move(a).val; int &&k = std::move(a).k; int &&j = static_cast<A &&>(a).k;
  return (int)z + k + j;
}
int main() { A a{1.0, 3}; std::printf("%g %d\n", use(a), local()); return 0; }
