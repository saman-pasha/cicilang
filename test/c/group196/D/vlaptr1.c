#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int n = 3;
struct S { int k; double d; };
static int sum(int r, int c, int (*m)[c]) { int s = 0; for (int (*p)[c] = m; p < m + r; p++) for (int j = 0; j < c; j++) s += (*p)[j]; return s; }
static void fill(int r, int c, int m[r][c]) { int (*q)[c] = m; for (int i = 0; i < r; i++, q += 1) for (int j = 0; j < c; j++) q[0][j] = i * c + j; }
static int three(int a, int b, int c) {
  int (*x)[b][c] = malloc(a * sizeof *x); int v = 0;
  for (int i = 0; i < a; i++) for (int j = 0; j < b; j++) for (int k = 0; k < c; k++) x[i][j][k] = v++;
  int r = x[a - 1][b - 1][c - 1] * 100 + x[1][0][1]; r += (int)((char *)&x[1] - (char *)x); r += (int)((char *)&x[1][1] - (char *)&x[1][0]);
  free(x); return r;
}
static int inloop(void) { int t = 0; for (int i = 1; i < 5; i++) { typedef char T[i]; T a[2]; int (*p)[i] = 0; memset(a, i, sizeof a); t += sizeof(T) * 100 + sizeof a + sizeof *p + a[1][i - 1]; } return t; }
int main(void) {
  int r = 4, c = 5; int (*m)[c] = malloc(sizeof(int[r][c])); fill(r, c, m); printf("%d %d\n", sum(r, c, m), m[3][4]); free(m);
  printf("%d\n", three(2, 3, 4)); printf("%d\n", inloop());
  struct S (*sp)[n] = malloc(2 * sizeof *sp); sp[1][2].k = 9; sp[1][0].d = 1.5; n = 1; printf("%d %d %g\n", (int)sizeof *sp, sp[1][2].k, (*(sp + 1))->d); printf("%d\n", (int)((char *)(sp + 1) - (char *)sp)); free(sp);
  double *dp = malloc(sizeof(double[c + 1])); dp[5] = 2.5; printf("%g %d\n", dp[5], (int)sizeof(double[c + 1])); free(dp);
  int v[r][c]; fill(r, c, v); int (*w)[c] = v + 2; printf("%d %d %d\n", (*w)[1], w[-1][0], (int)((char *)w - (char *)v)); w--; --w; printf("%d\n", w[0][3]); w -= -3; printf("%d\n", w[0][0]);
  int *flat = &v[0][0]; printf("%d\n", ((int (*)[c + 5])flat)[1][2]); char *cs = (char *)v; printf("%d\n", (*(int (*)[r][c])cs)[2][2]);
  typedef int Row[c]; Row *rw = v; c = 2; printf("%d %d %d\n", rw[1][1], (int)sizeof(Row), (int)sizeof rw[0]); Row single; for (int i = 0; i < 5; i++) single[i] = i; printf("%d %d\n", single[4], (int)(sizeof single / sizeof single[0]));
  int cond = r > 1 ? (int)sizeof(char[r]) : 0; printf("%d %d\n", cond, (int)_Alignof(int[r]));
  int (*pp)[r]; int (**ppp)[r] = &pp; pp = (int (*)[r])v; printf("%d %d\n", (*ppp)[1][1], (*(*ppp + 2))[0]);
  const int (*cp)[r] = (const int (*)[r])v; printf("%d %d\n", cp[1][1], (int)(cp + 1 == cp ? 0 : 1)); int idx = 0; int (*se)[r + idx++] = (void *)v; printf("%d %d %d\n", idx, se[idx][0], idx);
  return 0;
}
