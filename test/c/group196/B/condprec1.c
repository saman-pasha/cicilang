/* a conditional whose condition is an arithmetic operator over a truth value (1.6.196) */
#include <stdbool.h>
int g(int);
#define PICK(a, b) a + b ? 1 : 2
#define BOTH(a, b) ((a) + (b) ? 1 : 2)
struct S { _Bool b : 1; int *p; int k; };
int f(int k, _Bool b, int *p, int j, struct S *s) {
  int a = k + b ? 2 : 3;
  a += k + !j ? 2 : 3;
  a += k + (j == 2) ? 2 : 3;
  a += k + (j && k) ? 2 : 3;
  a += (k + b) ? 2 : 3;
  a += k & b ? 1 : 2; a += k & (b) ? 1 : 2;
  a += k * b ? 1 : 2;
  a += k << b ? 1 : 2;
  a += k == b ? 1 : 2;
  a += k + j ? 1 : 2;
  a += k + j > 2 ? 1 : 2;
  a += g(k - b ? 1 : 2);
  a += k - s->b ? 1 : 2;
  a += 1 + s->p ? 1 : 2;
  a += PICK(k, b);
  a += BOTH(k, b);
  a += BOTH(k, j > 2);
  a += k & j == 2 ? 1 : 2;
  a += k + b ? k - b ? 1 : 2 : k & b ? 3 : 4;
  a += k + b ?: 4;
  a += k ^ (j, b) ? 1 : 2;
  a += k ^ (int)b ? 1 : 2;
  a += k + (b ? 1 : 0) ? 1 : 2;
  a += k + *p ? 1 : 2;
  a += k + true ? 1 : 2;
  if (sizeof(k + b ? 1 : 2)) a++;
  for (; k + b ? 1 : 0; ) k--;
  return k | b
    ? a
    : 2;
}
