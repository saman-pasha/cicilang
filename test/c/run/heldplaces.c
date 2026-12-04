#include <stdio.h>
struct P { int x, y; };
struct Q { struct P p; int z; int w; };
struct S { char c[2]; int z; };
struct T { struct S s[2]; };
static int f(int v) { printf("f%d ", v); return v; }
int main(void) {
  struct Q q = { .z = f(1), .p = { f(2), f(3) }, .p.y = f(4), .w = f(5) };
  struct Q r = { .w = f(6), .p.x = f(7), .z = f(8), .p.y = f(9) };
  struct Q u = { .p = { f(10), f(11) }, .p.x = f(12), .z = f(13) };
  struct P pp = { 5, 6 };
  struct Q v = { .p.y = f(14), .z = f(15), .p = pp, .w = f(16) };
  printf("\n%d %d %d %d | %d %d %d | %d %d %d | %d %d %d %d\n", q.p.x, q.p.y, q.z, q.w, r.p.x, r.p.y, r.z, u.p.x, u.p.y, u.z, v.p.x, v.p.y, v.z, v.w);
  struct T t = { 200, 100, 4, 250, 2, 5 };
  struct Q e = { 1, 2, 3, .p.x = 4 };
  struct P a[2] = { 1, 2, 3, 4, [0].y = 7 };
  printf("%d %d %d %d | %d %d %d | %d %d %d\n", t.s[0].c[0], t.s[0].c[1], t.s[1].c[0], t.s[1].z, e.p.x, e.p.y, e.z, a[0].x, a[0].y, a[1].x);
  return 0;
}
