// cicilang 1.6.156: what the rules of 1.6.156 keep -- a union whose variant member is a library class, with its own
// constructor and destructor, and one of an aggregate of the library; braced mem-initializers of a pack of one, of two
// and of none, and the library's own braced packs; a class value that no conversion makes the member's record, its
// braces elided, beside one that converts and one of the record; the C library's static functions called; overloads of
// which one is noexcept
#include <cstdio>
#include <string>
#include <array>
#include <optional>
#include <tuple>
#include <memory>
#include <variant>
#include <vector>
#include <byteswap.h>
union U { std::string s; int i; U() : i(3) {} ~U() {} };
union A { std::array<int, 2> a; int i; };
struct S2 { std::string s; int k; };
struct P { int x, y; };
template <class... T> struct S { int a; S(T... t) : a{t...} {} };
template <class... T> struct Q { P p; Q(T... t) : p{t...} {} };
template <class... T> struct Z { int a; Z(T... t) : a{t...} {} };
struct I { int a; int c; };
struct O { I i; int b; };
struct X { operator int() const { return 5; } };
struct Y { operator I() const { return I{7, 8}; } };
int f(int x) noexcept { return x + 1; }
int f(double x) { return (int)x * 2; }
int main() {
  U u; A a; a.i = 4; S2 p; p.k = 5;
  std::printf("%d %d %d %zu\n", u.i, a.i, p.k, p.s.size());
  S<int> s(3); Q<int, int> q(4, 5); Z<> z;
  std::optional<P> o; o.emplace(P{6, 7});
  std::tuple<int, double> tp{8, 9.5};
  auto sp = std::make_shared<P>(P{10, 11});
  std::variant<int, P> v{std::in_place_index<1>, P{12, 13}};
  std::vector<P> vs; vs.emplace_back(P{14, 15});
  std::printf("%d %d %d %d %d %d %g %d %d %d\n", s.a, q.p.x, q.p.y, z.a, o->y, std::get<0>(tp), std::get<1>(tp), sp->y, std::get<1>(v).x, vs[0].y);
  O e = { X(), 3, 2 };
  O m = { Y(), 4 };
  O r = { I{9, 10}, 11 };
  std::printf("%d %d %d / %d %d %d / %d %d %d\n", e.i.a, e.i.c, e.b, m.i.a, m.i.c, m.b, r.i.a, r.i.c, r.b);
  std::printf("%x %x %d %d\n", (unsigned)__bswap_32(0x01020304u), (unsigned)__bswap_16(0x0102), f(2), f(2.5));
  return 0;
}
