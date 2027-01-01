#include <string.h>
#include <stdio.h>
enum E { A, B, C }; struct P { int x, y; unsigned bf : 3; int sb : 4; }; typedef unsigned long ul;
int cmp(int a, unsigned b, char c, unsigned char uc, short s, ul l, long ll, enum E e, struct P *p, size_t n, const char *str) {
  int r = 0;
  if (a < b) r++; if (b > a) r++; if (a == b) r++; if (a == uc) r++; if (c < b) r++; if (uc < b) r++; if (s != b) r++;
  if (ll < l) r++; if (a < l) r++; if (e < b) r++; if (e < a) r++; if (p->bf < b) r++; if (p->sb < b) r++; if (p->bf < a) r++;
  for (int i = 0; i < n; i++) r++;
  for (int i = 0; i < strlen(str); i++) r++;
  for (int i = 0; i < sizeof(int) * 4; i++) r++;
  if (a < 5u) r++; if (-1 < b) r++; if (1 < b) r++; if (a + 1 < b) r++; if ((a & 7) < b) r++; if (uc + 1 < b) r++; if (a * uc < b) r++; if (a % 3 < b) r++;
  if ((int)b < b) r++; if ((unsigned)a < b) r++; if (r ? a : 1) r++; if ((r ? uc : 1) < b) r++; if ((r ? a : 1) < b) r++; if (a == 5u) r++; if (b == -1) r++;
  while (a-- > b) r++; if (p->x != sizeof(int)) r++; if (a > n - 1) r++; if (a <= (ul)3) r++;
  if (uc == a) r++; if (a == (unsigned char)b) r++; if (l == a) r++; if (ll == b) r++; if (b == ll) r++; r += a < b ? 1 : 2; if (1 << a < b) r++; if (2 << a < b) r++; if (~uc < b) r++; if (!a < b) r++;
  return r;
}
