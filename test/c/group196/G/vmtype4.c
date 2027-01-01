#include <stdio.h>
static int sum(int n, int (*p)[n], int m) { int s = 0; for (int i = 0; i < m; i++) for (int j = 0; j < n; j++) s += p[i][j]; return s; }
static int sum3(int n, int m, int p[][n][m]) { return p[1][n - 1][m - 1] + (int)sizeof(p[0]) + (int)sizeof(p[0][0]); }
static int last(int n, int m, int (*p)[n][m]) { int (*r)[m] = p[1]; int *e = r[n - 1]; return e[m - 1] + (*p)[0][1] + r[1][0]; }
int main(int argc, char **argv) {
  int n = argc + 1, m = argc + 2, a[2][n], b[2][n][m];
  for (int i = 0; i < 2; i++) for (int j = 0; j < n; j++) a[i][j] = i * 10 + j;
  for (int i = 0; i < 2; i++) for (int j = 0; j < n; j++) for (int k = 0; k < m; k++) b[i][j][k] = i * 100 + j * 10 + k;
  printf("%d %d %d\n", sum(n, a, 2), sum3(n, m, b), last(n, m, b));
  int (*pp)[n][m] = &b[1], (*pr)[m] = b[1];
  printf("%d %d %d\n", (*pp)[1][2], pr[1][2], (*pr)[0]);
  __auto_type h = &a[1];
  printf("%d %zu\n", (*h)[1], sizeof *h);
  int (*ap[2])[n] = {a, a + 1};
  printf("%d %d\n", (*ap[1])[1], ap[0][1][0]);
  struct { int (*f)(int); int x; } st = {0, 3};
  return st.x - 3;
}
