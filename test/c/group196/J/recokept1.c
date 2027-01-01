// what the rules of a size, a jump, a place and a step keep in C (1.6.214)
#include <stdio.h>
struct F { int bf : 5; int w; };
struct C { const int k; int a; };
extern int ext[];
int sz(void) { return (int)(sizeof(void) + sizeof ext[0] + _Alignof(int[]) + sizeof(int(*)[])); }
int ext[3] = {1, 2, 3};
int sw(int n) { int r = 0; switch (n) { case 1: { int a[n + 1]; a[0] = 4; r = a[0]; } case 2: r++; break; case 3: { int b[n]; b[2] = 1; r = b[2]; break; } default: r = 9; } return r; }
int gt(int n) { int a[n]; a[0] = n; if (n > 1) goto l; a[0] = 0; l: return a[0]; }
int main(void) {
  struct F b = {3, 4}; struct C c = {1, 2}, *p = &c; int n = 3, i = 0; int m[2][3] = {{1, 2, 3}, {4, 5, 6}};
  c.a += 5; ++p->a; ++(*p).a; ++*&n; ++m[1][2]; --(n); ++(int){3};
  b.bf++; b.w += (int)sizeof(b.bf + 1); __typeof__(b.w) w = b.w; __typeof__(+b.bf) v = b.bf;
  for (int x = 0; x < 3; x++) i += x ? x : 0;
  char s[] = "abc"; s[0]++; "abc"[i > 9 ? 1 : 0];
  unsigned long u = sizeof(int) * 2 + 1; long d = &m[1][0] - &m[0][0]; int *q = &n; q = q + (int)sizeof(char) - 1;
  printf("%d %d %d %d %d %d %d\n", sz(), sw(1), sw(2), sw(3), sw(4), gt(1), gt(5));
  printf("%d %d %d %d %d %d %s %lu %ld %d\n", c.a, n, m[1][2], w, v, i, s, u, d, *q);
  return 0; }
