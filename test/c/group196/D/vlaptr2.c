#include <stdio.h>
int f(int n, int a[][n]) { return a[1][0]; }
int g(int n) { int m[2][n]; m[1][0] = 7; int (*p)[n] = m; int (*q)[n] = &m[1]; return f(n, m) + f(n, p) + (*q)[0] + (p == m) + (q > p) + (p + 1 == q); }
struct T { int n; int (*p)[]; };
int h(int n) { int m[n][n]; int s = 0; for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) m[i][j] = i * j; int (*p)[n]; for (p = m; p != m + n; ++p) for (int *q = *p; q != *p + n; q++) s += *q; return s; }
int k(int n) { goto L; L:; int (*p)[n] = 0; { int q[n]; q[0] = 1; p = &q; n = (*p)[0]; } return n + (int)sizeof *p; }
int main(void) { printf("%d %d %d\n", g(3), h(4), k(5)); return 0; }
