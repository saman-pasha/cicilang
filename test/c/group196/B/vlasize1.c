#include <stdio.h>
int main(void) {
  int n = 3; int v[n][n]; int w[n]; int u[2][n];
  printf("%zu %zu %zu\n", sizeof v / sizeof v[0], sizeof w / sizeof w[0], sizeof u / sizeof u[0]);
  printf("%zu\n", 100 % sizeof v[0]);
  printf("%zu\n", 100 / sizeof *u);
  typedef int T[n]; printf("%zu\n", 100 / sizeof(T));
  if (sizeof v[0] == 0) puts("zero");
  int (*p)[n] = v; printf("%zu\n", 48 / sizeof *p);
  int s = 1 << sizeof v[0]; printf("%d\n", s);
  char c = sizeof v[0] + 200; printf("%d\n", c);
  return 0;
}
int f(int m, int a[m][m]) { return (int)(sizeof a[0] / sizeof(int)); }
struct F { int n; int d[]; };
int g(void) { struct F *p = 0; (void)p; return sizeof(struct F) + _Alignof(struct F); }
