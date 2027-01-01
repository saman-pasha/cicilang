/* C17 6.7.9/17-19: an initializer that overrides an earlier one of the same subobject, its side effects not evaluated, and a
   positional item after a designator of two steps in the place after the designated one (1.6.115) */
#include <stdio.h>
struct p { int a, b; };
struct q { struct p x; int c; };
struct r { struct q y; int z[2]; int w; };
union v { struct p s; int t; };
int t[4] = { [0 ... 3] = 1, [2] = 5 };
struct p g = { 1, 2, .a = 9 };
struct q gq = { .x = { 1, 2 }, .x.a = 7, .c = 3 };
struct q g1 = { .x.a = 1, 2, 3 };
int g2[3][2] = { [0][1] = 5, 6, 7 };
struct r g3 = { .y.x.b = 1, 2, 3, 4, 5 };
int n;
static int f(void) { return ++n; }
int main(void) {
  struct p p0 = { 3, 4 };
  struct q y1 = { .x = p0, .x.a = 7, .x.b = 8, .x.a = 9 };
  union v u2 = { .s.a = 1, .s.b = 2, .t = 5 };
  struct q y3 = { .x.a = f(), .x = { 3, 4 } };
  int a5[2][2] = { [0] = { 1, 2 }, [0][1] = 5, [1] = { 3, 7 }, [1] = { 4 } };
  int arr[4] = { 1, 2, 3, [1] = 8, 9 };
  int arr2[2] = { [0] = f(), [0] = 2 };
  union v u9 = { .s.a = f(), .s.b = f(), .t = 6 };
  struct q y6 = { .x.a = 1, 2, 3 };
  struct r r3 = { .y.x.b = 1, 2, 3, 4, 5 };
  struct p cl = (struct p){ .a = f(), .b = 2, .a = 3 };
  struct q y10 = { .x = p0, .x.a = 7, .x = { 6 } };
  printf("%d %d %d %d %d %d\n", t[0], t[2], g.a, g.b, gq.x.a, gq.x.b);
  printf("%d %d %d | %d %d %d %d %d\n", g1.x.a, g1.x.b, g1.c, g2[0][1], g2[1][0], g2[1][1], g2[2][0], g2[2][1]);
  printf("%d %d %d %d %d %d\n", g3.y.x.a, g3.y.x.b, g3.y.c, g3.z[0], g3.z[1], g3.w);
  printf("%d %d %d %d %d %d\n", y1.x.a, y1.x.b, u2.t, y3.x.a, y3.x.b, a5[0][1]);
  printf("%d %d %d %d %d %d\n", a5[1][0], a5[1][1], arr[1], arr[2], arr[3], arr2[0]);
  printf("%d %d %d %d | %d %d %d %d %d %d\n", u9.t, y6.x.a, y6.x.b, y6.c, r3.y.x.a, r3.y.x.b, r3.y.c, r3.z[0], r3.z[1], r3.w);
  printf("%d %d %d %d %d\n", cl.a, cl.b, y10.x.a, y10.x.b, n);
  return 0;
}
