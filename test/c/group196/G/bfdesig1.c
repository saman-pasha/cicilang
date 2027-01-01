// a designator beside an unnamed bit-field, at file scope: the list made positional has no place for it (1.6.196)
#include <stdio.h>
struct A { int a; int : 0; int v[2]; int d; } x = { 1, 2, 3, 4 };
struct A y = { 1, .v = { 5 }, 6 };
struct A z = { 1, 2, .d = 4 };
struct B { int a : 3; int : 5; struct { int p, q; }; int : 0; int e; } b = { 1, 2, 3, 4 };
struct B c = { 1, .q = 3, 4 };
int main(void) { static struct A w = { .a = 1, 2, 3, 4 }; struct A l = { .a = 1, 2, 3, 4 };
  printf("%d %d %d %d\n", x.a, x.v[0], x.v[1], x.d); printf("%d %d %d %d\n", y.a, y.v[0], y.v[1], y.d); printf("%d %d %d %d\n", z.a, z.v[0], z.v[1], z.d);
  printf("%d %d %d %d\n", b.a, b.p, b.q, b.e); printf("%d %d %d %d\n", c.a, c.p, c.q, c.e); printf("%d %d %d %d\n", w.a, w.v[0], w.v[1], w.d); printf("%d %d %d %d\n", l.a, l.v[0], l.v[1], l.d); return 0; }
