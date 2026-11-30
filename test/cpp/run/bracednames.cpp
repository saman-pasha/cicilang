// braced functional casts through a type's name and a decltype that narrow not, and a free operator that takes nullptr
// beside a member operator that takes an int (1.6.80)
#include <cstdio>
using I = int;
typedef double D;
typedef long L;
struct P { int a; };
using PP = P;
int run() {
  int v = 3; short s = 4;
  I a = I{v}; D b = D{v * 1.5}; L c = L{s}; D e = D{2};
  decltype(v) f = decltype(v){7};
  PP p = PP{9};
  std::printf("%d %.2f %ld %.1f %d %d\n", a, b, c, e, f, p.a);
  return 0;
}
struct S { int v; int operator+(int k) { return v + k; } };
int operator+(S s, decltype(nullptr)) { return 50 + s.v; }
int main() { S s{1}; std::printf("%d %d\n", s + nullptr, s + 2); return run(); }
