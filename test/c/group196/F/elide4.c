#include <stdio.h>
enum Dir { l, r }; struct V { enum Dir d[2]; int n; }; struct W { struct V v; enum Dir e; };
struct V mk(void) { struct V v = {l, r, 5}; return v; }
int main(void) { struct V a = {l, r, 5}; struct W wa[2] = {a, r, {{l, l, 6}, l}}; struct W w = {a, r}; struct W wb[] = {mk(), r, mk(), l, mk()}; static struct W ws[1] = {l, r, 7, r};
 printf("%d %d %d %d %d %zu %d\n", wa[0].v.n, wa[0].e, wa[1].v.n, w.v.n, wb[2].v.n, sizeof wb / sizeof *wb, ws[0].v.n); return 0; }
