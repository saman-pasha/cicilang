#include <initializer_list>
#include <utility>
extern "C" int printf(const char *, ...);
struct B1 { int bm1 = 0; }; struct D1 : B1 { int dm1 = 0; }; int f1(const D1 &d1) { return d1.bm1 * 10 + d1.dm1; } int g1(D1 d1) { return d1.bm1 * 10 + d1.dm1; }
int go1() { D1 a1{1, 2}; D1 b1 = {1, 2}; D1 c1{{1}, 2}; return f1({1, 2}) - 12 + g1({1, 2}) - 12 + f1({1}) - 10 + f1({{1}, 2}) - 12 + f1(D1{1, 2}) - 12 + a1.dm1 - 2 + b1.bm1 - 1 + c1.dm1 - 2; }
struct B2 { int bm2 = 0; }; struct D2 : B2 { int dm2 = 0; }; struct G2 { static int f2(const D2 &d2) { return d2.bm2 * 10 + d2.dm2; } static int g2(D2 d2, int) { return d2.bm2 * 10 + d2.dm2; } };
int go2() { return G2::f2({1, 2}) - 12 + G2::g2({1, 2}, 0) - 12; }
struct B3 { }; struct G3 { G3(char *) : v3(2) { } G3(B3 &&) : v3(4) { } G3(signed char) : v3(5) { } G3(...) : v3(99) { } int v3; }; int go3() { return G3("str").v3 - 99; }
enum class F4 { f0_4 }; const int ic4 = 1; struct G4 { G4(F4 &&) : v4(1) { } G4(wchar_t &&) : v4(4) { } template <class T4, int N4> G4(T4 (&)[N4]) : v4(5) { } int v4; }; int go4() { return G4(std::move(ic4)).v4 - 4; }
enum E5 { e0_5 }; const int ic5 = 1; struct G5 { template <class T5> G5(std::initializer_list<T5>) : v5(2) { } G5(wchar_t &&) : v5(4) { } G5(E5) : v5(6) { } int v5; }; int go5() { return G5(std::move(ic5)).v5 - 4; }
struct G6 { G6(char *const &) : v6(1) { } G6(int &) : v6(2) { } int v6; }; template <class Q6> int f6(Q6 *) { if constexpr (requires { Q6("str"); }) return 1; else return 0; } int go6() { return f6((G6 *)nullptr); }
struct B7 { int bm7 = 0; }; struct Y7 { operator B7() const { return {}; } operator bool() { return true; } };
struct G7 { G7(unsigned short) : v7(2) { } G7(...) : v7(99) { } int v7; }; int f7(G7 g7) { return g7.v7; } int go7() { Y7 y7; G7 h7 = y7; const Y7 cy7{}; G7 k7(cy7); return f7(y7) - 99 + h7.v7 - 99 + k7.v7 - 99; }
struct B8 { int bm8 = 0; }; struct Y8 { operator B8() const { return {}; } operator bool() { return true; } };
struct G8 { G8(int *) : v8(2) { } G8(...) : v8(99) { } G8(const G8 &g8) : v8(g8.v8 + 1000) { } int v8; }; int f8(G8 g8) { return g8.v8; } int go8() { Y8 y8; G8 g8(y8); G8 h8 = y8; return g8.v8 - 99 + h8.v8 - 99 + f8(y8) - 99; }
struct Y9 { operator int() { return 3; } }; struct G9 { G9(long a9) : v9((int)a9) { } int v9; }; int f9(G9 g9) { return g9.v9; } int go9() { Y9 y9; G9 g9(y9); return g9.v9 - 3; }
struct Y10 { operator int() { return 3; } }; struct G10 { G10(long a10) : v10((int)a10) { } int v10; }; int f10(G10 g10) { return g10.v10; } int go10() { Y10 y10; G10 g10{y10}; G10 h10 = {y10}; return f10({y10}) + g10.v10 + h10.v10 - 9; }
struct S11 { int g11() { return 1; } int h11() const { return 2; } int k11() & { return 3; } int l11() && { return 4; } int m11() const & { return 5; } int n11() volatile { return 6; } int p11(int) { return 7; } int q11(long) const { return 8; } template <class T11> int r11(T11) { return 9; } };
template <class Q11> int f11(Q11 q11) { const Q11 cq11{}; volatile Q11 vq11{}; int n11 = 0;
  if constexpr (requires { cq11.g11(); }) n11 |= 1; if constexpr (requires { cq11.h11(); }) n11 |= 2; if constexpr (requires { Q11{}.k11(); }) n11 |= 4; if constexpr (requires { q11.l11(); }) n11 |= 8; if constexpr (requires { Q11{}.l11(); }) n11 |= 16; if constexpr (requires { Q11{}.m11(); }) n11 |= 32;
  if constexpr (requires { vq11.g11(); }) n11 |= 64; if constexpr (requires { vq11.n11(); }) n11 |= 128; if constexpr (requires { cq11.p11(1); }) n11 |= 256; if constexpr (requires { cq11.q11(1); }) n11 |= 512; if constexpr (requires { cq11.r11(1); }) n11 |= 1024; if constexpr (requires { q11.r11(1); }) n11 |= 2048; if constexpr (requires { cq11.n11(); }) n11 |= 4096; return n11; }
int go11() { return f11(S11{}) == 2 + 16 + 32 + 128 + 512 + 2048 ? 0 : 1; }
struct S12 { int f12(int &) { return 1; } int f12(const int &) const { return 2; } int f12(long) volatile { return 3; } };
int go12() { S12 s12; const S12 cs12{}; volatile S12 vs12; int i12 = 1; const int ci12 = 1; return s12.f12(i12) - 1 + cs12.f12(i12) - 2 + cs12.f12(ci12) - 2 + vs12.f12(1) - 3; }
struct S13 { int f13(int &) { return 1; } int f13(const int &) const { return 2; } }; int go13() { S13 s13; const int ci13 = 1; return s13.f13(ci13) - 2; }
struct S14 { int f14(int) & { return 1; } int f14(int) && { return 2; } int f14(int) const & { return 3; } int f14(int) const && { return 4; } static int g14(int) { return 5; } int g14(long) { return 6; } };
int go14() { S14 s14; const S14 cs14{}; return s14.f14(1) - 1 + S14{}.f14(1) - 2 + cs14.f14(1) - 3 + static_cast<const S14 &&>(cs14).f14(1) - 4 + s14.g14(1) - 5 + s14.g14(1l) - 6 + cs14.g14(1) - 5; }
struct B15 { int f15(int) { return 1; } int f15(int) const { return 2; } }; struct D15 : B15 { using B15::f15; int f15(long) { return 3; } int g15() const { return f15(1); } int g15() { return f15(1); } int k15() const { return f15(1); } };
int go15() { D15 d15; const D15 cd15{}; return d15.f15(1) - 1 + cd15.f15(1) - 2 + d15.f15(1l) - 3 + d15.g15() - 1 + cd15.g15() - 2 + d15.k15() - 2; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
}
