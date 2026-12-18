#include <lk_macstring.h>
void f(char *d, const char *s, int n) {
  memcpy(d, s, (n, 4));
  strcpy(d, (n, s));
}
#define LOCAL(a, b) (a, b)
void g(char *d, const char *s, int n) {
  int y = LOCAL(n, 2);
  memset(d, (n, 0), 4);
  strcpy((n, d), s);
  (void)y;
}
