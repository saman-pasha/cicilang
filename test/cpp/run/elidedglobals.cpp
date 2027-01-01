// global arrays of records whose items the run time makes, their items' braces elided (1.6.91; [dcl.init.aggr]/16): a run of
// scalar items fills one element's members in order, a union's first member, and a braced item or a value of the record is one
// element; the bound where none is written is the count of the elements
#include <cstdio>
struct P { int x; };
struct Q { int a; int b; };
union U { int i; float f; };
P mk() { return P{5}; }
int gv = 1;
P t1[2] = { { gv }, gv };
Q t2[2] = { gv, 2, gv, 4 };
Q t3[] = { gv, 2, { gv, 4 } };
Q t4[2] = { { gv, 2 }, gv };
P t5[2] = { gv, mk() };
static P t6[3] = { gv };
U t7[2] = { gv, gv + 1 };
int main() {
  std::printf("%d %d\n", t1[0].x, t1[1].x);
  std::printf("%d %d %d %d\n", t2[0].a, t2[0].b, t2[1].a, t2[1].b);
  std::printf("%d %d %d\n", (int)(sizeof t3 / sizeof t3[0]), t3[1].a, t3[1].b);
  std::printf("%d %d %d %d\n", t4[0].a, t4[0].b, t4[1].a, t4[1].b);
  std::printf("%d %d\n", t5[0].x, t5[1].x);
  std::printf("%d %d %d\n", t6[0].x, t6[1].x, t6[2].x);
  std::printf("%d %d\n", t7[0].i, t7[1].i);
  return 0;
}
