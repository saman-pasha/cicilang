// ... with a designator inside the braces, beside designated lists of the whole, bases, arrays and templates (1.6.196)
#include <cstdio>
struct S { int a; struct { int b, c; }; union { int u; float f; }; int d; };
struct B { int x; }; struct D : B { int y; struct { int p, q; }; };
struct Z { int n[2]; struct { int m[2]; int k; }; };
struct T { S s; D d; };
template <class X> struct W { X v; struct { X i, j; }; };
int main() {
  S s1 = { .a = 1, .c = 3, .d = 4 }; S s2 = { .a = 1, .b = 2, .u = 5 }; S s3 = { 1, { .c = 7 }, { .u = 8 }, 9 };
  D d1 = { { 1 }, 2, { 3, 4 } }; D d2 = { 1, 2, 3, 4 }; Z z1 = { { 1, 2 }, { { 3, 4 }, 5 } }; Z z2 = { 1, 2, 3, 4, 5 }; Z z3 = { { 1 }, { { 3 }, 5 } };
  T t = { { 1, { 2, 3 }, { 4 }, 5 }, { { 6 }, 7, { 8, 9 } } }; W<int> w = { 1, { 2, 3 } }; W<double> wd{ 1.5, { 2.5 } };
  std::printf("%d %d %d %d %d\n", s1.a, s1.b, s1.c, s1.u, s1.d); std::printf("%d %d %d %d\n", s2.b, s2.u, s2.d, s2.c); std::printf("%d %d %d %d\n", s3.b, s3.c, s3.u, s3.d);
  std::printf("%d %d %d %d | %d %d %d %d\n", d1.x, d1.y, d1.p, d1.q, d2.x, d2.y, d2.p, d2.q); std::printf("%d %d %d | %d %d %d | %d %d %d\n", z1.m[0], z1.m[1], z1.k, z2.m[0], z2.m[1], z2.k, z3.n[1], z3.m[1], z3.k);
  std::printf("%d %d %d %d %d %d\n", t.s.c, t.s.u, t.s.d, t.d.x, t.d.p, t.d.q); std::printf("%d %g %g\n", w.j, wd.i, wd.j); }
