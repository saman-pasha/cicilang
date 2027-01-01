#include <stdio.h>
int main(void) { int n = 3, i = 0; int a[n], g[4][n]; n = 10; __typeof__(a) b; printf("%d\n", (int) sizeof b); __typeof__(g) h; printf("%d\n", (int) sizeof h);
  __typeof__(g[i++]) t, u; printf("%d %d %d\n", (int) sizeof t, (int) sizeof u, i); __typeof__(int[n++]) x, y; printf("%d %d %d\n", (int) sizeof x, (int) sizeof y, n);
  int m = 2; { int m = 5; int v[m]; { int m = 9; __typeof__(v) w; printf("%d %d\n", (int) sizeof w, m); } } typedef __typeof__(g[i++]) G; G p, q; printf("%d %d %d %d\n", (int) sizeof p, (int) sizeof(G), i, m);
  for (int k = 1; k < 4; k++) { int r[k]; __typeof__(r) s; __typeof__(&r) z = &r; printf("%d %d\n", (int) sizeof s, (int) sizeof *z); }
  __typeof__(g) *pg = &g; printf("%d %d\n", (int) sizeof *pg, (int) sizeof **pg); extern __typeof__(printf) printf; __typeof__(n) nn = 4; return nn; }
