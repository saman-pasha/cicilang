#include <cstdio>
#include <typeinfo>
struct B2 { virtual int f() const { return 1; } int d = 5; };
struct M2 : virtual B2 {}; struct O2 : virtual B2 { int f() const override { return 2; } };
struct T2 : M2, O2 {}; struct T3 : T2 { int e = 3; }; struct Z { virtual int z() { return 0; } }; struct T4 : T2, Z { int f() const override { return 44; } };
int main() {
  T3 t3; T2 *p = &t3; T4 t4; T2 &r4 = t4; M2 *m = p;
  printf("%d %d %d\n", typeid(*p) == typeid(T3), typeid(r4) == typeid(T4), typeid(*m) == typeid(T3));
  printf("%d %d %d\n", dynamic_cast<T3 *>(p) != nullptr, dynamic_cast<T4 *>(p) != nullptr, dynamic_cast<Z *>(&r4) == &t4);
  printf("%d %d\n", dynamic_cast<O2 *>(m) == static_cast<O2 *>(p), dynamic_cast<void *>(m) == p);
  printf("%d %d %d\n", __is_polymorphic(T2), __is_polymorphic(M2), __is_polymorphic(T3));
  printf("%d %d %d\n", p->f(), r4.f(), m->f());
  int (T2::*q)() const = &T2::f; printf("%d %d\n", (p->*q)(), (r4.*q)());
  printf("%d\n", p->d);
  return 0;
}
