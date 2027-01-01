// ... and the widths that C++ takes, their layouts and their values (1.6.196)
#include <cstdio>
struct A { int a : 40; char b; };
struct B { char c : 12; int d : 3; };
struct C { bool b : 3; unsigned u : 33; long l : 70; };
struct H { static const int n = 5; }; int n = 9; struct H2 : H { unsigned b : n; };
int main() { A a; a.a = -5; a.b = 7; B b; b.c = 100; b.d = 2; C c; c.b = true; c.u = 0xffffffffu; c.l = -1; H2 h; h.b = 31;
  printf("%zu %zu %zu %d %d %d %d %u %ld %u\n", sizeof(A), sizeof(B), sizeof(C), a.a, a.b, b.c, b.d, c.u, (long)c.l, h.b); }
