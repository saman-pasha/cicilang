// a positional item after a deep designator goes to a struct whose first member is an unnamed bit-field, and past one (1.6.196)
#include <stdio.h>
struct T { struct { int p, q; } m; struct In { int : 4; int x, y; } s; int b; };
struct T g = { .m.q = 1, 2, 3, 4 };
struct W { int a[2]; int : 0; struct In s[2]; int k; } w = { .a[1] = 5, 6, 7, 8, 9, 10 };
int main(void) { static struct T s = { .m.q = 1, 2, 3, 4 }; struct T l = { .m.q = 1, 2, 3, 4 }; struct W v = { .a[1] = 5, 6, 7, 8, 9, 10 };
  printf("%d %d %d %d %d\n", g.m.p, g.m.q, g.s.x, g.s.y, g.b); printf("%d %d %d %d %d\n", s.m.p, s.m.q, s.s.x, s.s.y, s.b); printf("%d %d %d %d %d\n", l.m.p, l.m.q, l.s.x, l.s.y, l.b);
  printf("%d %d %d %d %d %d %d\n", w.a[0], w.a[1], w.s[0].x, w.s[0].y, w.s[1].x, w.s[1].y, w.k); printf("%d %d %d %d %d %d %d\n", v.a[0], v.a[1], v.s[0].x, v.s[0].y, v.s[1].x, v.s[1].y, v.k); return 0; }
