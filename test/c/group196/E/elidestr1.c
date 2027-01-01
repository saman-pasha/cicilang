#include <stdio.h>
const char *ss[2][2] = { "a", "b", { "c", "d" } }; int m[3][2] = { 1, 2, { 3, 4 }, 5 }; int n[2][2][2] = { 1, 2, { 3, 4 }, { { 5 }, 6 } }; struct P { int a, b; } p[3] = { 1, 2, { 3, 4 }, 5 };
struct Q { int k[2]; struct P p; } q[2] = { { { 1, 2 }, 3, 4 }, 5, 6, 7, 8 };
int main(void) { int lm[3][2] = { 1, 2, { 3, 4 }, 5 }; const char *ls[2][2] = { "a", "b", { "c", "d" } };
  printf("%s%s%s%s %d%d%d%d%d%d %d%d%d%d%d%d%d%d %d%d%d%d%d\n", ss[0][0], ss[0][1], ss[1][0], ss[1][1], m[0][0], m[0][1], m[1][0], m[1][1], m[2][0], m[2][1], n[0][0][0], n[0][0][1], n[0][1][0], n[0][1][1], n[1][0][0], n[1][0][1], n[1][1][0], n[1][1][1], p[0].a, p[0].b, p[1].a, p[1].b, p[2].a);
  printf("%d%d%d%d%d%d%d%d %d%d%d %s%s\n", q[0].k[0], q[0].k[1], q[0].p.a, q[0].p.b, q[1].k[0], q[1].k[1], q[1].p.a, q[1].p.b, lm[1][0], lm[1][1], lm[2][0], ls[1][0], ls[0][1]); return 0; }
