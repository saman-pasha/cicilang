#include <stdio.h>
int x, arr[2]; int f(void) { return 0; } struct s { _Bool a, b; int c; } y = { 1, arr, 3 }; _Bool z[3] = { f, "a", 0 };
_Bool q = !&x, r = &x && 1, t = &x != 0, u = &x ? 1 : 0, v = (_Bool)&x, w = (int *)&x, aa = &arr[1], bb = "a" + 1, cc = &y.c; struct s *ps = &(struct s){ &x, 0, 2 };
_Bool dd = (long)&x, ee = &y, ff = &y.a, gg = 0.5, hh = L"a", ii = (int[]){1}, jj = &(int){2};
int main(void) { static _Bool s = &x, s2 = "b"; static struct s l = { f, 1, 1 }; static _Bool s3 = &&lab; lab: printf("%d%d%d%d%d%d\n", y.a, y.b, z[0], z[1], z[2], s); printf("%d%d%d%d%d%d%d%d%d%d\n", q, r, t, u, v, w, aa, bb, cc, ps->a); printf("%d%d%d%d%d%d%d%d%d%d%d\n", s2, l.a, l.b, dd, ee, ff, gg, hh, ii, jj, s3); return 0; }
