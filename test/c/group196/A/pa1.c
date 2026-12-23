#include <stdio.h>
#define A(x) x
#define B(x, ...) printf(x, ##__VA_ARGS__)
#define C0() 7
#define D(x, y, ...) (x y __VA_ARGS__)
#define E(...) sizeof(#__VA_ARGS__)
#define P2(x, y) (x + 0 y)
int main(void) {
  B("a\n"); B("%d\n", 1); B("%d %d\n", 1, 2);
  printf("%d %d %d\n", C0(), C0( ), (int) E());
  int q = D(1, +2); int r = D(1, + 2, +3); int w = P2(1, ); int z = P2(1,);
  A();
  printf("%d %d %d %d %d\n", q, r, w, z, A((1, 2)));
  printf("%d\n", P2(
     1,
     +4));
  return 0;
}
