// An enum with no written type and no negative value is an unsigned int, as clang's integer type of it (1.6.106): a bit-field
// of it is read with no sign, a conversion to a wider type takes no sign, and C promotes it to an unsigned int, so that
// `e > -1' is false; an enum with a negative value is an int, and one that no unsigned int holds keeps its type.
#include <stdio.h>
enum U { big = 5, two = 2 };
enum N { neg = -3, pos = 3 };
enum W { w0 = 0, wbig = 0x80000000u };
enum { anon1 = 1, anon2 = 2 } av = anon2;
typedef enum { t1 = 1 } TE;
unsigned sum(enum U a, unsigned b) { return a + b; }
struct B { enum U u : 3; enum N n : 3; };
int main(void) {
  struct B b = {0}; b.u = 6; b.n = 3;
  enum U e = big; enum N m = pos; enum W w = wbig; TE te = t1;
  printf("%d %d %d %d %d\n", e > -1, m > -1, w > 0, av > -1, te > -1);
  printf("%ld %ld %lu\n", (long) (e - 6), (long) w, (unsigned long) (e * -1));
  printf("%u %d %d\n", sum(e, 1), (int) sizeof(e), (int) sizeof(enum W));
  long long l = e; l -= 6; printf("%lld %d\n", l, (e - 6) / 2 > 0);
  printf("%d %d %d %d\n", (int) b.u, (int) b.n, b.u > -1, b.u - 7 < 0);
  switch (e) { case big: puts("big"); break; default: puts("other"); }
  return 0;
}
