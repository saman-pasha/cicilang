// ... and what C++ takes of one
#include <cstddef>
#include <cstdio>
#include <map>
#include <set>
#include <vector>
#include <type_traits>
#include <bitset>
#include <string>
#include <functional>
enum class EC { A, B, C }; enum class Fl : unsigned { None = 0, R = 1, W = 2 }; enum U { U0, U1 }; enum class Eb : bool { N, Y };
constexpr Fl operator|(Fl a, Fl b) { return static_cast<Fl>(static_cast<unsigned>(a) | static_cast<unsigned>(b)); } constexpr bool operator!(Fl a) { return a == Fl::None; } Fl &operator|=(Fl &a, Fl b) { return a = a | b; } EC &operator++(EC &e) { e = e == EC::C ? EC::A : EC(int(e) + 1); return e; } EC operator++(EC &e, int) { EC o = e; ++e; return o; } int operator+(EC e) { return static_cast<int>(e); } bool operator&(Fl a, Fl b) { return (unsigned)a & (unsigned)b; }
template<class E> constexpr auto under(E e) { return static_cast<std::underlying_type_t<E>>(e); } template<class T> bool same(T a, T b) { return a == b; } template<class T> int kind(T) { return 1; } int kind(int) { return 2; } int over(EC) { return 3; } int over(double) { return 4; } void ell(int n, ...) { (void)n; }
struct S { EC e = EC::B; Fl f{}; EC get() const { return e; } bool is(EC x) const { return e == x; } };
int main() {
  EC e = EC::A; ++e; e++; std::printf("%d %d %d\n", +e, e == EC::C, e > EC::A); Fl f = Fl::R | Fl::W; f |= Fl::R; std::printf("%u %d %d %d\n", under(f), !f, !Fl::None, f & Fl::W);
  std::map<EC, int> m; m[EC::B] = 5; m[EC::A] = 6; std::set<EC> s{EC::C, EC::A}; std::vector<EC> v{EC::A, EC::B, EC::C}; int n = 0; for (EC x : v) switch (x) { case EC::A: n += 1; break; case EC::B: n += 10; break; default: n += 100; } std::printf("%d %d %zu %d\n", m.begin()->second, m.count(EC::C) != 0, s.size(), n);
  std::byte b{0x0f}; b |= std::byte{0xf0}; b = b & std::byte{0x3c}; b <<= 1; std::printf("%d %d\n", std::to_integer<int>(b), b == std::byte{0x78}); std::printf("%d %d %d %d %d\n", kind(e), over(e), over(U1), same(e, EC::C), int(Eb::Y)); S q; std::printf("%d %d %d\n", q.is(EC::B), q.get() == EC::B, static_cast<int>(q.f));
  std::bitset<4> bs(static_cast<unsigned long>(EC::C)); std::printf("%s %zu\n", bs.to_string().c_str(), std::hash<EC>{}(EC::B)); ell(1, e, f); EC a[2] = {EC::B}; EC *p = a; std::printf("%d %d\n", *p == EC::B, (int)p[1]); auto l = [](EC x) { return x == EC::A ? 1 : 2; }; std::printf("%d %d\n", l(a[0]), U1 + 2); int ar[3] = {7, 8, 9}; std::printf("%d %d\n", ar[U1], ar[static_cast<int>(EC::C)]);
  EC c1 = n > 3 ? EC::A : EC::B; U u = U0; u = U1; int iu = u, k = u + 1; std::printf("%d %d %d\n", (int)c1, iu, k); return 0; }
