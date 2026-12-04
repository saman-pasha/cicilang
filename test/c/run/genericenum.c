// C's _Generic over an enum (1.6.111): an enum is compatible with its integer type (C17 6.7.2.2/4), an unsigned int where no
// value is negative, an int where one is, the type that holds a value past an int's; a pointer to it with a pointer to that type.
#include <stdio.h>
enum E { A, B };
enum F { F0 = -1, F1 };
enum G { G0, G1 = 0x80000000 };
typedef enum { T0, T1 } TT;
enum H { H0, H1 = 0x100000000 };
#define K(x) _Generic((x), unsigned: 1, int: 2, long: 4, unsigned long: 5, default: 3)
static enum E pick(int i) { return i ? B : A; }
int main(void) {
  enum E e = B; enum F f = F1; enum G g = G1; TT t = T1; enum H h = H1; const enum E ce = A;
  printf("%d %d %d %d %d %d\n", K(e), K(f), K(g), K(t), K(h), K(ce));
  printf("%d %d %d %d\n", K(A), K(G1), K(H1), K(e + 0));
  printf("%d %d %d\n", _Generic(&e, unsigned *: 1, int *: 2, default: 3), _Generic(&f, unsigned *: 1, int *: 2, default: 3), _Generic(&t, unsigned *: 1, int *: 2, default: 3));
  printf("%d %d\n", K(pick(1)), _Generic(e, enum E: 7, default: 8));
  printf("%d\n", _Generic(f, enum E: 1, int: 2, default: 3));
  return 0;
}
