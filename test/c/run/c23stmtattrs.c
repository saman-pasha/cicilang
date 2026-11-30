/* C23's attributes on a statement (1.6.82): [[fallthrough]] in a switch was read as a list literal; and C23's forms beside it */
#include <stdio.h>
enum small : unsigned char { A = 1, B = 200 };
constexpr int K = 3 * 4;
[[nodiscard]] static int f(int x) { return x + 1; }
struct [[maybe_unused]] pt { int a; };
int main(void) {
  int arr[K] = {};
  struct pt p = {};
  unsigned m = 0b1010;
  int big = 1'000'000;
  enum small s = B;
  for (unsigned i = 9; i < 12; i++)
    switch (i) {
    case 10: [[fallthrough]];
    case 11: printf("%u ten or eleven\n", i); break;
    default: [[maybe_unused]] int unused = 0; printf("%u other\n", i); break;
    }
  [[maybe_unused]] int after = f(1);
  printf("%d %d %u %d %d %zu %d\n", arr[3], p.a, m, big, (int)s, sizeof(enum small), after);
  return 0;
}
