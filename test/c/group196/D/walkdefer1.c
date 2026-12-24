#include <stdlib.h>
int f(int a) {
  char *p = malloc(4);
  defer(p) { free(p); }
  if (!p) return 1;
  p[0] = 1;
  return a 3;
}
int last(void) { return u1; }
