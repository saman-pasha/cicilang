#include <stdio.h>
#include <stdlib.h>
int f(int n) {
  int a[n], *p = a; for (int i = 0; i < n; i++) p[i] = i;
  int (*q)[n] = &a; int s = (*q)[n - 1]; q++; s += (int)((char *)q - (char *)a);
  char (*(*r)[n])[3] = malloc(sizeof *r); s += sizeof *r + sizeof (*r)[0] + sizeof *(*r)[0]; free(r);
  int (*arr[2])[n]; arr[0] = &a; arr[1] = arr[0] + 1; s += (*arr[0])[2] + (int)((char *)arr[1] - (char *)arr[0]);
  struct L { int k; int v[4]; } l[n]; l[n - 1].v[3] = 5; s += l[n - 1].v[3] + sizeof l; struct L (*lp)[n] = &l; s += (*lp)[n - 1].v[3]; s += lp[0][n - 1].v[3];
  { int n = 2; int (*z)[n] = (int (*)[n])a; s += z[1][1] * 1000; } 
  return s; }
int g(int n, int m[n][n + 1], int k) { return m[k][k + 1] + (int)sizeof m[0] + (int)sizeof *m; }
double tr(int n, double a[restrict static n][n]) { double t = 0; for (int i = 0; i < n; i++) t += a[i][i]; return t; }
int sw(int n) { switch (n) { case 3: { int (*p)[n] = malloc(sizeof *p); (*p)[2] = 4; int r = (*p)[2]; free(p); return r; } default: return 0; } }
int (*mk(int n, int m))[4] { return malloc(sizeof(int[n][4])); }
int main(void) { int b[3][4]; for (int i = 0; i < 12; i++) b[i / 4][i % 4] = i; double d[2][2] = { { 1, 2 }, { 3, 4 } };
  int (*o)[4] = mk(2, 3); o[1][3] = 8; int oo = o[1][3]; free(o);
  printf("%d %d %g %d %d\n", f(4), g(3, b, 1), tr(2, d), sw(3), oo); return 0; }
