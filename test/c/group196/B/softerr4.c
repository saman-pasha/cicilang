#include <stdio.h>
static count = 3;
extern ext;
ext = 4;
add(a, b) int a; int b; { return a + b; }
twice(x) { return 2 * x; }
const lim = 9;
main() {
  auto z = 5;
  register i;
  static s = 7;
  const k = 6;
  for (i = 0; i < 2; i++) z += add(i, count);
  printf("%d %d %d %d %d %d\n", z, s, k, ext, twice(4), lim);
  { unsigned u = 3; printf("%u\n", u); }
  return 0;
}
