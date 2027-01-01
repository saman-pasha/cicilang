#include <stdio.h>
#define AT(m, i) ((m)[(i)])
void f(int *p, int k, int *q) {
  k = 3
  (*p)++;
  k = AT(p, 1)
  (*q)--;
  k = AT(p, 1)
  AT(q, 2) = 4;
  if (k) (*p)++;
  k = q[1]
  (void) k;
  k = 1 +
    k(2);
  k = *p
  (k) = 3;
  int m = 5
  (*p)++;
  return
  (3)(4);
}
