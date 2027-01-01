/* C enumerations whose values an int or an unsigned int holds not: clang's type of each, a long or an unsigned long, its size,
   its values, its sign, and its enumerators' types (1.6.109) */
#include <stdio.h>
enum F { F0 = -1, F1 = 0x100000000 };
enum G { G0 = 0, G1 = 0xFFFFFFFF };
enum H { H0 = 1, H1 = 0x100000000, H2 };
enum K { K0 = -1, K1 = 0x7FFFFFFF };
enum M { M0 = 0, M1 = 0xFFFFFFFFFFFFFFFF };
enum N { N0 = -0x100000000, N1 = 1 };
typedef enum { T0, T1 = 0x200000000 } T;
struct S { enum F f; int i; enum H h; };
enum F gf = F1;
enum H ga[2] = { H1, H2 };
static long pick(enum F f) { switch (f) { case F0: return 1; case F1: return 2; } return 0; }
int main(void) {
  enum F f = F1; enum G g = G1; enum H h = H1; enum K k = K1; enum M m = M1; enum N n = N0;
  struct S s = { F1, 7, H2 }; T t = T1; enum F *p = &gf;
  printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof(enum F), sizeof(enum G), sizeof(enum H), sizeof(enum K), sizeof(enum M), sizeof(enum N), sizeof(T));
  printf("%ld %u %lu %d %lu %ld %lu\n", (long)f, (unsigned)g, (unsigned long)h, (int)k, (unsigned long)m, (long)n, (unsigned long)t);
  printf("%d %d %d %d %d %d\n", f > 0, g > 0, h > 0, (enum F)-1 < 0, n < 0, (enum G)-1 > 0);
  printf("%zu %zu %zu %zu\n", sizeof F1, sizeof G1, sizeof H2, sizeof N0);
  printf("%zu %ld %lu %lu\n", sizeof(struct S), (long)*p, (unsigned long)ga[1], (unsigned long)s.h);
  printf("%ld %ld %ld %d\n", pick(F0), pick(F1), pick((enum F)5), s.i);
  return 0;
}
