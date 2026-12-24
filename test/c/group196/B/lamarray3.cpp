#include <stdio.h>
struct P { char c[100]; int n; };
int main() {
  char big[300]; for (int i = 0; i < 300; i++) big[i] = (char)i; P p{}; p.c[99] = 7; int s = 5; P arr[3] = {}; arr[2].n = 9; double d[70] = {}; d[69] = 2.5;
  auto f = [big, &s, p, arr, d]() mutable { big[0]++; s++; return big[0] + big[255] + p.c[99] + arr[2].n + (int)(d[69] * 2); };
  big[255] = 0; arr[2].n = 1; d[69] = 0;
  printf("%d\n", f()); printf("%d %d %d %d\n", f(), big[0], s, (int)sizeof(f));
  auto g = f; printf("%d %d\n", g(), f());
  auto h = [=] { return [=] { return big[299] + (int)sizeof(big); }(); }; big[299] = 0; printf("%d\n", h());
  return 0;
}
