#include <string.h>
#define SETZ(T, p) mem##set((T##_t *)p, 0, sizeof(p))
#define NOTCMP(a, b) (!a == b)
#define NOTCMP2(a, b) (JOIN(!, a) == b)
#define DIVS(a, op) (sizeof(a) / sizeof((a)[0]) op##= 1)
typedef int my_t;
int f(int *q, int a, int b) {
  SETZ(my, q);
  if (NOTCMP(a, b)) return 1;
  return *q;
}
int main(void) { return 0; }
