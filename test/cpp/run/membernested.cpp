// Classes defined in a member's declaration (1.6.108; [class.mem], [class.nest]): `struct In { ... } in;' is the nested class, then
// the member of its type -- a named one, one of C's form, an unnamed one of C++'s form, at two levels, in an array and behind a
// pointer, a union and a class with a base, in a namespace, its enumerators by the nested class's name, and its name outside
#include <cstdio>
struct B0 { int b = 1; };
namespace ns {
struct A {
  struct P { int x, y; } ps[3], *pp;
  union U { int i; float f; } u;
  struct D : B0 { int d = 5; int sum() const { return b + d; } } dd;
  struct O { struct I { int z = 9; } i; int get() const { return i.z; } } o;
  struct { int anon = 6; } an;
  struct In { enum K { P0, Q0 } k = Q0; } in, in2;
  enum Mode { Off, On };
  Mode m = On;
  void flip() { m = (m == On) ? Off : On; in.k = In::P0; }
  int hv() const { return o.get() + in.k + in2.k; }
  A() { ps[1].x = 3; u.i = 7; pp = 0; }
};
}
struct C { struct Q { int q; } q; };
int main() {
  ns::A a; ns::A::P p{1, 2}; C c; c.q.q = 4; C::Q q2{5};
  std::printf("%d %d %d %d %d %d %d %d", a.ps[1].x, a.u.i, a.dd.sum(), a.o.get(), a.o.i.z, a.an.anon, a.hv(), p.x + p.y);
  a.flip();
  std::printf(" %d %d %d %d", a.hv(), (int) a.m, c.q.q, q2.q); std::putchar(10);
  return a.pp == 0 ? 0 : 1;
}
