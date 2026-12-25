#include <compare>
struct B1 { int x; auto operator<=>(const B1 &) const = default; };
struct B2 { int y; auto operator<=>(const B2 &) const = default; };
struct D2 : B1, B2 { int a; auto operator<=>(const D2 &) const = default; };
int main() { D2 c{{1}, {2}, 3}, d{{1}, {3}, 2}, e{{0}, {9}, 9}; if (!(c < d) || !(e < c) || !(d > c) || c == d || !(c == c)) return 1; return 0; }
