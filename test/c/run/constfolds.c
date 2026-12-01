/* constants that clang folds (1.6.92): an enumerator's value over a const floating object, a cast of one and its arithmetic, and
   an array's bound of a bit count beside a const local, a static's and a file's */
#include <stdio.h>
const double kd = 2.5;
const float kf = 1.75f;
const double third = 1.0 / 3;
enum { E1 = (int)kd, E2 = (int)(kd * 2), E3 = (int)-kd, E4 = (int)(kf + kf), E5 = (int)(third * 300), E6 = (int)2.5 };
int g[__builtin_ffs(8) * 2];
int h[__builtin_popcount(255u) + (int)kd];
int main(void) {
  const int n = 2;
  static int a[n * __builtin_ctz(8u)];
  static int b[n + __builtin_popcount(7u)];
  static int c[__builtin_clz(1u) - 30 + n];
  static int d[__builtin_parity(7u) + n];
  printf("%d %d %d %d %d %d\n", E1, E2, E3, E4, E5, E6);
  printf("%zu %zu %zu %zu %zu %zu\n", sizeof g / sizeof g[0], sizeof h / sizeof h[0], sizeof a / sizeof a[0], sizeof b / sizeof b[0],
         sizeof c / sizeof c[0], sizeof d / sizeof d[0]);
  return 0;
}
