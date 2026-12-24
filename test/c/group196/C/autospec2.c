#include <stdio.h>
constexpr auto kk = 12; constexpr auto kd = 0.25; static_assert(kk == 12);
typedef struct { int a, b; } P; enum E { X = 3 };
P mk(void) { return (P){ 1, 2 }; }
#define SHOW(x) printf("%d %zu\n", _Generic(&(x), int *: 1, const int *: 2, double *: 3, const double *: 4, char **: 5, const char **: 6, P *: 7, unsigned long *: 8, long *: 9, float *: 10, default: 0), sizeof(x))
static const auto gd = 2.5; auto volatile gv = 'a'; const auto gs = "abc";
int main(void) {
  double arr[3] = { 1, 2, 3 }; static const auto z = 7UL; auto const pc = arr; auto _Alignas(32) al = 1;
  const auto p = mk(); auto __attribute__((aligned(64))) q = 1.5f; const auto e = X;
  SHOW(gd); SHOW(gs); SHOW(z); SHOW(al); SHOW(p); SHOW(q); SHOW(pc[0]);
  printf("%d %d %d\n", (int)((unsigned long)&al % 32), (int)((unsigned long)&q % 64), p.b + e + gv);
  for (auto i = 0.5; i < 2; i += 0.5) printf("%g ", i);
  auto a = 1, b = 2; printf("%d\n", a + b); { static auto n = 5; n++; printf("%d\n", n); }
  SHOW(kk); SHOW(kd); constexpr auto lk = 5u; int v[lk]; SHOW(v[0]); thread_local static auto tl = 9; SHOW(tl);
  return 0;
}
