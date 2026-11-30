// the braced lists that no narrowing makes: constants that fit, wider targets, a braced assignment and result, a bool's
// own values, an enumerator, a constant fold of floating literals and a long double constant (1.6.75)
#include <cstdio>
struct S { int a; double b; };
enum E { e0, e1 };
int g() { return {7}; }
int h(long v) { return (int)v; }
int main() {
  int x{3}; x = {4}; char c{65}; const int k = 66; char d{k}; double e{3}; float f{2.5}; unsigned u{7}; long l{x};
  S s{1, 2}; int a[2] = {1, 2}; bool b{true}; bool b1{1}; short sh{x > 0}; int ei{e1}; float q{1.0 / 4.0}; double ld{1.5L};
  long long ll{x}; unsigned long ul{u}; x = {};
  float big{16777218}; signed char m{-128}; unsigned char uc{255}; short s2{-32768};
  std::printf("%d %c %c %g %g %u %ld %d %g %d %d %d %d %d %g %g %lld %lu %d %d\n", x, c, d, e, f, u, l, s.a, s.b, a[1], b, b1, sh, ei, q, ld, ll, ul, g(), h({x}));
  std::printf("%g %d %d %d\n", big, m, uc, s2);
  return 0;
}
