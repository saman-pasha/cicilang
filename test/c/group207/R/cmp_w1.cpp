#include <compare>
extern "C" int printf(const char *, ...);
struct A1 { int k; }; struct D1 { A1 a; bool operator==(const D1 &p) const = default; };
int go1() { D1 x{}; return x.a.k; }
struct C2 { int &k; bool operator==(const C2 &p) const = default; };
int go2() { int i = 3; C2 c{i}; return c.k; }
struct A3 { int k; bool operator==(const A3 &) const = default; }; struct D3 { A3 a; auto operator<=>(const D3 &p) const = default; };
int go3() { D3 x{{1}}, y{{1}}; return x == y; }
struct A4 { int k; bool operator==(const A4 &) const = default; bool operator<(const A4 &o) const { return k < o.k; } }; struct D4 { A4 a; std::strong_ordering operator<=>(const D4 &p) const = default; };
int go4() { D4 x{{1}}, y{{2}}; return (x < y) + 2 * (x == y) + 4 * (x > y); }
struct B5 { int k; auto operator<=>(const B5 &) const = default; }; struct A5 { int k; auto operator<=>(const A5 &) const = default; bool operator<(const A5 &) const = default; bool operator>=(const A5 &) const = default; bool operator!=(const A5 &) const = default; };
int go5() { A5 x{1}, y{2}; bool (A5::*p)(const A5 &) const = &A5::operator<; return (x < y) + 2 * (x >= y) + 4 * (x != y) + 8 * (x.*p)(y); }
struct A6 { int k; friend auto operator<=>(const A6 &, const A6 &) = default; friend bool operator<(const A6 &, const A6 &) = default; friend bool operator!=(const A6 &, const A6 &) = default; };
int go6() { A6 x{1}, y{2}; return (x < y) + 2 * (x >= y) + 4 * (x != y) + 8 * operator<(x, y); }
struct A7 { int k; bool operator==(const A7 &) const; auto operator<=>(const A7 &) const = default; };
bool A7::operator==(const A7 &) const = default;
struct B7 { int k; friend bool operator==(const B7 &, const B7 &); };
bool operator==(const B7 &, const B7 &) = default;
int go7() { A7 x{1}, y{2}; B7 a{1}, b{1}; return (x == y) + 2 * (x < y) + 4 * (a == b); }
union U8 { int a; float b; bool operator==(const U8 &) const = default; };
int go8() { U8 u{3}; return u.a; }
class P9 { int k; bool operator==(const P9 &) const = default; public: P9(int k) : k(k) { } }; struct Q9 { P9 p; bool operator==(const Q9 &) const = default; };
int go9() { Q9 q{P9(3)}; return 0; }
template <class T> struct V10 { T t; auto operator<=>(const V10 &) const = default; bool operator==(const V10 &) const = default; }; struct N10 { };
int go10() { V10<int> a{1}, b{2}; V10<N10> n{}; return (a < b) + 2 * (a == b); }
struct E11 { bool operator==(const E11 &) const = default; auto operator<=>(const E11 &) const = default; };
struct F11 { E11 e; int a[2][2]; double d; auto operator<=>(const F11 &) const = default; };
int go11() { E11 e, f; F11 g{{}, {{1, 2}, {3, 4}}, 0.5}, h{{}, {{1, 2}, {3, 5}}, 0.5}; return (e == f) + 2 * (e < f) + 4 * (g < h) + 8 * (g == h) + 16 * ((g <=> h) == std::partial_ordering::less); }
struct V12 { int k; auto operator<=>(const V12 &p) const = default; };
int go12() { V12 v; bool a = v == 3; bool b = 3 == v; bool c = v < 3; bool d = 3 >= v; bool e = v != 3; bool f = 3 != v; return 0; }
struct U13 { int k; bool operator==(const U13 &p) const = default; };
int go13() { U13 u; bool f = u == 3; bool g = u != 4; bool h = 4 != u; bool i = u < u; return 0; }
struct V14 { int k; bool operator==(const V14 &) const = default; auto operator<=>(const V14 &p) const = default; };
int go14() { V14 v; bool a = v == 3; bool b = 3 == v; bool c = v < 3; bool d = 3 >= v; bool e = v != 3; return 0; }
struct V15 { int k; friend auto operator<=>(const V15 &p, const V15 &q) = default; };
int go15() { V15 v; bool a = v == 3; bool b = 3 == v; bool c = v < 3; bool d = 3 >= v; bool e = v != 3; return 0; }
struct V16 { int k; bool operator==(V16 p) const = default; };
int go16() { V16 v; bool a = v == v; return 0; }
struct V17 { int k; bool operator==(const V17 &p) = default; };
struct W17 { int k; bool operator==(const W17 &p) const & = default; };
struct X17 { int k; int operator==(const X17 &p) const = default; };
struct Y17 { int k; bool operator==(Y17 &p) const = default; };
struct Z17 { int k; bool operator==(int p) const = default; };
struct A17 { int k; bool operator<(const A17 &p) const = default; bool operator!=(const A17 &p) const = default; };
struct B17 { int k; friend bool operator==(B17 p, B17 q) = default; friend bool operator==(const B17 &p, B17 q) = default; };
struct C17 { int &k; bool operator==(const C17 &p) const = default; };
struct D17 { A17 a; bool operator==(const D17 &p) const = default; };
struct E17 { V17 a; bool operator==(const E17 &p) const = default; };
struct G17 { }; struct F17 { G17 g; bool operator==(const F17 &p) const = default; };
int go17() { F17 f{}; bool a = f == f; int i = 0; C17 c{i}, d{i}; bool b = c == d; D17 x{}; bool e = x == x; E17 y{}; bool g = y == y; return 0; }
int main() { return 0; }
