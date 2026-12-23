#include <compare>
#include <cstdio>
struct A { int x; friend auto operator<=>(const A &, const A &) = default; };
struct B { double y; int x; friend auto operator<=>(const B &, const B &) = default; };
struct C { int v[2]; A a; friend std::strong_ordering operator<=>(const C &, const C &) = default; friend bool operator==(const C &, const C &) = default; };
struct D { int x; friend bool operator==(D, D) = default; };
int main() { A a{1}, b{2}; B c{1.5, 2}, d{1.5, 1}, n{__builtin_nan(""), 1}; C e{{1, 2}, {3}}, f{{1, 2}, {4}};
  printf("%d %d %d %d\n", a < b, a > b, a == b, a != b); printf("%d %d %d %d\n", c < d, c > d, c == c, n < c);
  printf("%d %d %d %d\n", (c <=> n) == std::partial_ordering::unordered, e < f, e == f, e <= f); printf("%d %d\n", D{1} == D{1}, D{1} != D{2}); return 0; }
