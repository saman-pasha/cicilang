#include <stdio.h>
#include <string.h>
int main(void) { int b[24]; for (int i = 0; i < 24; i++) b[i] = i; int n = 3, i = 0; int a[4][n]; memset(a, 0, sizeof a);
  int (*p)[n] = (int (*)[n]) b; __typeof__(p++) q = p; printf("%d %d %d\n", (int) (p - (int (*)[n]) b), (*q)[0], (int) sizeof(*q));
  __typeof__(*p++) *r = p; printf("%d %d %d\n", (*r)[0], (int) sizeof(*r), (int) (p - (int (*)[n]) b));
  int (*z)[n] = (__typeof__(p++)) b; printf("%d %d\n", (*z)[1], (*p)[0]);
  printf("%d\n", (int) sizeof(__typeof__(*p++))); printf("%d\n", (*p)[0]);
  __typeof__(&a[i++]) s = a; printf("%d %d\n", i, (int) sizeof(*s)); for (int k = 0; k < 2; k++) { __typeof__(a[i++]) t; printf("%d %d\n", i, (int) sizeof t); }
  printf("%d\n", (int) (sizeof(a[i++]) / sizeof(a[0][0]))); printf("%d\n", i); int w = i > 100 ? (int) sizeof(a[i++]) : 5; printf("%d %d\n", w, i);
  memcpy(a[1], b, sizeof(a[i > 0 ? i-- : 0])); printf("%d %d %d\n", a[1][0], a[1][2], i); return (int) sizeof(*(p = z)) + (*p)[2]; }
