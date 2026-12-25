#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static double *lo(double *a, double *b, double v) { long n = b - a; while (n > 0) { long h = n / 2; double *m = a + h; if (*m < v) { a = ++m; n -= h + 1; } else n = h; } return a; }
static const char *skip(const char *s, int k) { const char *t = s, *u = s; if (k) t = u++; else t = ++u; if (k > 1) t = --u; if (k > 2) t = u--; return t; }
static int cnt(const char *s) { const char *p = s, *q; int n = 0; while (*p) { q = p++; if (*q == 'a') n++; } return n; }
int main(void) { double d[5] = {1, 2, 3, 4, 5}; printf("%d %d\n", (int)(lo(d, d + 5, 3) - d), (int)(lo(d, d + 5, 9) - d)); printf("%s %s %s\n", skip("xyz", 0), skip("xyz", 1), skip("xyz", 2)); printf("%d\n", cnt("banana")); char *m = (char *)malloc(8); strcpy(m, "abc"); char *w = m, *z; z = ++w; if (w != m) z = w++; printf("%c%c\n", *z, *w); free(m); return 0; }
