#include <compare>
#include <cstdio>
extern "C" int printf(const char *, ...);
struct E1 { bool operator==(const E1 &) const { printf("E1 "); return false; } }; struct F1 { bool operator==(const F1 &) const { printf("F1 "); return true; } };
struct D1 : F1, E1 { int k; bool operator==(const D1 &) const = default; }; struct G1 : E1 { int k; bool operator==(const G1 &) const = default; }; struct H1 : F1 { int k; friend bool operator==(const H1 &, const H1 &) = default; };
int go1() { D1 a{{}, {}, 1}, b{{}, {}, 1}; G1 c{{}, 2}, d{{}, 2}; H1 e{{}, 3}, f{{}, 3}, g{{}, 4}; int r = (a == b) + 2 * (c == d) + 4 * (e == f) + 8 * (e == g) + 16 * (e != g); printf("%d\n", r); return 0; }
struct P2 { double d; std::partial_ordering operator<=>(const P2 &) const = default; }; struct W2 { int k; std::weak_ordering operator<=>(const W2 &o) const { return k % 10 <=> o.k % 10; } bool operator==(const W2 &o) const { return k % 10 == o.k % 10; } };
struct A2 { P2 p; int i; auto operator<=>(const A2 &) const = default; }; struct B2 { W2 w; int i; auto operator<=>(const B2 &) const = default; }; struct C2 : B2 { A2 a; auto operator<=>(const C2 &) const = default; };
struct L2 { int k; bool operator<(const L2 &o) const { return k < o.k; } bool operator==(const L2 &o) const { return k == o.k; } }; struct M2 { L2 l; int j; std::weak_ordering operator<=>(const M2 &) const = default; };
int go2() { double n = __builtin_nan(""); A2 a{{1}, 1}, b{{n}, 1}, c{{1}, 2}; printf("%d %d %d %d %d\n", (a <=> b) == std::partial_ordering::unordered, a < b, a > b, a < c, (a <=> c) < 0); B2 x{{11}, 1}, y{{1}, 1}, z{{1}, 0}; static_assert(__is_same(decltype(x <=> y), std::weak_ordering)); static_assert(__is_same(decltype(a <=> b), std::partial_ordering)); static_assert(__is_same(decltype(C2{} <=> C2{}), std::partial_ordering)); printf("%d %d %d\n", x == y, x > z, (x <=> y) == 0); M2 m{{1}, 5}, o{{2}, 0}, q{{1}, 7}; printf("%d %d %d %d\n", m < o, m < q, o > q, (m <=> m) == 0); return 0; }
struct A3 { int k; auto operator<=>(const A3 &) const = default; bool operator<(const A3 &) const { return true; } }; struct B3 { A3 a; auto operator<=>(const B3 &) const = default; };
int go3() { B3 x{{2}}, y{{1}}; printf("%d %d\n", x < y, x > y); return 0; }
struct B4 { int b; auto operator<=>(const B4 &) const = default; }; struct D4 : B4 { int d; auto operator<=>(const D4 &) const = default; }; struct E4 : B4 { int e; std::strong_ordering operator<=>(const E4 &) const = default; };
int go4() { D4 a{{1}, 2}, b{{3}, 2}, c{{1}, 2}; E4 x{{1}, 2}, y{{3}, 2}, z{{1}, 2}; printf("%d%d%d %d%d%d %d%d\n", a == b, a == c, a != b, x == y, x == z, x != y, a < b, y < x); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
}
