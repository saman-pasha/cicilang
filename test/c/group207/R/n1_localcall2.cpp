#include <cstdio>
#include <cmath>
#include <algorithm>
int f(int a) { return a; } namespace n { int g(int a) { return a + 1; } } using n::g; double h(double d) { return d; }
struct S { int f; int k(int a) { int g = a; return ::f(g) + n::g(g) + f; } };
template <class T> T m(T a) { int f = 2; return a + ::f(f); }
int main() {
  int f = 3; double g = 1.5; int puts = 1; int (*h)(int) = ::f; auto l = [](int a) { return a; }; auto &max = l; int abs = 4;
  std::puts("x"); int r = ::f(f) + n::g(2) + h(5) + max(3) + std::max(1, 2) + std::abs(-abs);
  { int f(int); r += f(4); { int f = 7; r += f + ::f(f); } }
  { int k = ::f(3); int g = n::g(k); r += g; }
  { int printf = 2; std::printf("%d\n", printf); }
  std::printf("%d %g %d %d %d\n", r, g, puts, S{ 1 }.k(2), m(5)); return 0;
}
