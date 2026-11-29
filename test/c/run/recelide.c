/* recelide.c (1.6.69): brace elision into a member of a struct, as clang takes it -- a local, a global, a static local, a
   struct nested twice, an array of structs and a compound literal: the safe part read the items against the members as
   written, `no owner behind: 'o.a' in init(int(1))', where the lowering elided them */
#include <stdio.h>
struct R { int k; int *p; };
struct O { struct R a; int z; };
struct P { struct O o; long w; };
struct Q { struct R r[2]; int n; };
int gi = 9;
struct O go = { 3, &gi, 4 };
int main(void) {
  int i = 4; struct O o = { 1, &i, 2 };
  static struct O so = { 16, &gi, 17 };
  struct P p = { 5, &i, 6, 7 };
  struct Q q = { 13, &i, 14, &gi, 15 };
  struct O c = (struct O){ 8, &gi, 10 };
  printf("%d %d %d | %d %d %d | %d %d %d | %d %d %d %ld\n", o.a.k, *o.a.p, o.z, go.a.k, *go.a.p, go.z, so.a.k, *so.a.p, so.z, p.o.a.k, *p.o.a.p, p.o.z, p.w);
  printf("%d %d %d %d %d | %d %d %d\n", q.r[0].k, *q.r[0].p, q.r[1].k, *q.r[1].p, q.n, c.a.k, *c.a.p, c.z);
  return 0;
}
