// rankconvkept.cpp (1.6.69): what the rule of two conversions of one rank after a class's conversion function keeps -- an
// exact match beside an integral conversion, a floating one beside a floating-integral one, a promotion, a class of two
// conversion functions, and an arithmetic argument beside them
#include <cstdio>
struct C { operator int() const { return 1; } };
struct D { operator double() const { return 1.5; } };
struct Ch { operator char() const { return 'a'; } };
struct Two { operator int() const { return 2; } operator long() const { return 3; } };
int f(int) { return 10; }
int f(unsigned long) { return 20; }
int g(long) { return 30; }
int g(double) { return 40; }
int h(int) { return 50; }
int h(long) { return 60; }
int k(int) { return 70; }
int main() {
  C c; D d; Ch ch; Two t;
  std::printf("%d %d %d %d %d %d\n", f(c), g(d), h(ch), k(t), f(3), g(2.5));
  return 0;
}
