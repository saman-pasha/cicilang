// an `auto' under a pointer at namespace scope is deduced from its initializer (1.6.172): a plain pointer, a pointer to const, a
// pointer to a pointer, a const pointer, a static one, over an array and a function's name, in a namespace, and two declarators
// of one pointee
#include <cstdio>
int g = 4; double d = 2.5; int *gp = &g; int arr[3] = {1, 2, 3}; int f() { return 7; }
auto *p1 = &g;
const auto *p2 = &g;
auto **p3 = &gp;
auto *const p4 = &d;
static auto *p5 = &g;
auto *p6 = arr;
auto *p7 = f;
namespace n { auto *q1 = &d, *q2 = &d; const auto &cr = g; auto *q3 = &g; }
auto *s1 = "text";
int main() {
  *p1 += 1; **p3 += 1; *p4 += 1.0; p6[1] = 20;
  std::printf("%d %d %d %g %d %d %d\n", *p1, *p2, **p3, *p4, *p5, p6[1] + arr[2], p7());
  std::printf("%g %g %d %d %c %d %d\n", *n::q1, *n::q2, n::cr, *n::q3, s1[1], (int)sizeof(*p4), (int)sizeof(**p3));
  return 0;
}
