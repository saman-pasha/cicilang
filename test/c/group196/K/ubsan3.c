/* ... GCC's nonnull and returns_nonnull, the program's and the C library's (1.6.214) */
#include <string.h>
__attribute__((nonnull)) int f(int *p, int x, char *q);
__attribute__((nonnull(2))) int g(int *p, int *q);
int h(int *__attribute__((nonnull)) p);
int f(int *p, int x, char *q) { return x; }
int g(int *p, int *q) { return 0; }
int h(int *p) { return 0; }
__attribute__((returns_nonnull)) int *r(int *p) { if (!p) return p; return p + 1; }
int main(int c, char **v) { int x; int *z = c > 5 ? &x : 0; char *y = c > 5 ? v[0] : 0; f(z, 1, y); g(&x, z); h(z); char b[4]; memcpy(b, y, 0); memset(y, 0, 0);
  int (*fp)(int *, int *) = g; fp(z, z); r(z); strlen("a"); return 0; }
