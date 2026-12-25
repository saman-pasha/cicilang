#include <stdio.h>
typedef long L; typedef unsigned U; typedef double D;
void f(L x, U u, int *p, int *q, D d, float g, char *s) {
  printf("%d %d %d %d\n", p - q, x * 2, sizeof(int) + 1, sizeof x);
  printf("%d %d %d %s\n", d * 2, g, s - s, u + 1);
  printf("%d %s %ld\n", (p - q) * 2, x << 1, -u);
  printf("%d %d\n", 1 ? x : 3, _Alignof(int)); printf("%*d %.*s\n", x, 1, p - q, s);
  int i = p - q; char c = p - q; int k = x * 2; char e = sizeof(int) + x; float h = d * 2; unsigned n = -x;
  if (p == p - q) ; if ((p - q) < u) ; if (x * 2 == u) ;
}
#include <string.h>
struct S { int a; } st;
void g(char *s, void *v) { printf("%d %d %d\n", strlen(s), strlen(s) + 1, strlen(s) * 2L); int i = strlen(s); strlen(s) + st; int k = strlen(s) - 1; *strlen(s); int *p = strlen(s); }
