// What the rule of two arithmetic conversions of one rank keeps (1.6.61): a promotion beside a conversion, an exact
// match, a pointer to void beside a bool, a fixed enum's underlying type, a class beside a number, a cross whose one side
// is better at each argument, defaults that do not tie, and members, statics and a namespace's
#include <cstdio>
enum class Small : char { x };
enum Fix : short { fa = 1 };
struct S { int a; };
namespace n { int g(int) { return 10; } int g(double) { return 11; } }
static int f(int) { return 1; }
static int f(long) { return 2; }
static int h(double) { return 3; }
static int h(long double) { return 4; }
static int p(bool) { return 5; }
static int p(void *) { return 6; }
static int u(short) { return 7; }
static int u(int) { return 8; }
static int c(S) { return 9; }
static int c(long) { return 12; }
static int k(int, long) { return 13; }
static int k(long, long) { return 14; }
static int d(long, int = 0) { return 15; }
static int d(int) { return 16; }
static int b(int) { return 17; }
static int b(unsigned long) { return 18; }
struct M { int m(int) { return 19; } int m(double) { return 20; } static int s(long) { return 21; } static int s(int) { return 22; } };
int main() {
  short sh = 3;
  float fl = 2.0f;
  bool bo = true;
  char ch = 'a';
  int x = 0;
  M o;
  std::printf("%d %d %d %d %d %d\n", f(sh), f(3), f(3L), f(bo), f(ch), h(fl));
  std::printf("%d %d %d %d %d\n", p(&x), p(true), u(fa), u(sh), u(3));
  std::printf("%d %d %d %d %d %d\n", c(S{1}), c(3), k(1, 2), k(1L, 2), d(3), d(3L));
  std::printf("%d %d %d %d %d %d %d\n", b(bo), o.m(3), o.m(2.5), o.m(fl), M::s(3), M::s(3L), n::g(3) + n::g(2.5));
  return 0;
}
