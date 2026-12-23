#include <stdlib.h>
int a[3];
int f(int *p) {
  int r = abs(a);
  r += abs(f);
  r += __builtin_abs(p);
  return r;
}
