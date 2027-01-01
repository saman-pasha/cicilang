/* C23'S AUTOS, A LATER DECLARATOR THAT NAMES AN EARLIER ONE (1.6.219) */
#include <stdio.h>
int main(void) {
  int v = 3; const auto a = v, b = a + 1, c = b * 2; static auto d = 4; auto const e = &v; volatile auto f = *e, g = f; int z[3] = {1, 2, 3};
  for (const auto i = v, j = i + 1; v < 5; v++) printf("%d %d\n", i, j);
  auto w = z, w2 = w + 1; const auto q = z[1] + a, r = q;
  printf("%d %d %d %d %d %d %d %d %d\n", a, b, c, d, f, g, *w2, q, r); return 0;
}
