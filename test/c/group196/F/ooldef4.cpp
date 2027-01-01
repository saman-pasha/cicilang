#include <compare>
#include <cstdio>
struct C { int a; double b[2]; bool operator==(const C &) const; };
bool C::operator==(const C &) const = default;
struct B { int z; auto operator<=>(const B &) const = default; };
struct D : B { int a; friend bool operator==(const D &, const D &); };
bool operator==(const D &, const D &) = default;
struct O { int a; char c; std::strong_ordering operator<=>(const O &) const; bool operator==(const O &) const; };
std::strong_ordering O::operator<=>(const O &) const = default;
bool O::operator==(const O &) const = default;
int main() {
  C p{1, {2, 3}}, q{1, {2, 3}}, r{1, {2, 4}}; std::printf("%d %d %d\n", p == q, p == r, p != r);
  D x{{1}, 2}, y{{1}, 2}, w{{2}, 2}; std::printf("%d %d\n", x == y, x == w);
  O a{1, 'a'}, b{1, 'b'}; std::printf("%d %d %d %d\n", a < b, a > b, a == b, a >= a);
}
