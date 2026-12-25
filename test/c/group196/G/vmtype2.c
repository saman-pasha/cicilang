#include <stdio.h>
static int take(int n, int (*p)[n]) { return p[1][0]; }
static int take4(int (*p)[4]) { return p[1][0]; }
static int c, d;
static int side(void) { return d++, 4; }
typedef struct { int k; } T;
int main(int argc, char **argv) {
  int n = argc + 3, m[3][n], fx[3][4] = {{1}, {2}, {3}};
  for (int i = 0; i < 3; i++) for (int j = 0; j < n; j++) m[i][j] = i * 10 + j;
  int (*p)[n] = m, (*q)[4] = m, (*r)[n] = fx;
  p = fx; q = p; p = m; r = q;
  printf("%d %d %d %d\n", take(n, m), take4(m), take(4, fx), take4(p));
  int cond = argc > 5;
  printf("%d\n", (cond ? p : q)[1][2]);
  printf("%d %d\n", *p[2], **(p + 2));
  int (*arr)[side()] = m; printf("%d %d %zu %d\n", d, arr[2][1], sizeof(*arr), d);
  { typedef int R[n]; typedef R M[2]; M mm; mm[1][2] = 5; R *rp = mm; printf("%d %zu %zu\n", rp[1][2], sizeof(M), sizeof mm[0]); }
  T (*tp)[n] = 0; printf("%zu %zu\n", sizeof(*tp), (size_t)((char *)(tp + 2) - (char *)tp));
  switch (n) { case 4: { int (*sp)[n] = m; printf("%d\n", sp[2][3]); } }
  int (**pp)[n] = &p; printf("%d %d\n", (*pp)[1][1], (**pp)[1]);
  extern int printf(const char *, ...);
  return 0;
}
