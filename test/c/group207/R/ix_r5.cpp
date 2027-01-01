#include <initializer_list>
#include <utility>
extern "C" int printf(const char *, ...);
extern "C" int puts(const char *);
struct P1 { int a1, b1; }; struct K1 { K1(P1 p1) : v1(p1.a1) { } K1(int a1, int b1) : v1(a1 + b1) { } int v1; }; int go1() { return K1({{1, 2}}).v1 - 1; }
struct P2 { int a2, b2; }; struct K2 { K2(P2 p2) : v2(p2.a2) { } K2(int a2) : v2(a2) { } int v2; }; template <class T2> int t2() { return T2({1, 2}).v2 - 1 + T2({3}).v2 - 3 + T2{{1, 2}}.v2 - 1; } int go2() { K2 k2({1, 2}), m2({3}); return t2<K2>() + k2.v2 - 1 + m2.v2 - 3; }
struct K3 { K3(std::initializer_list<int> l3) : v3((int)l3.size()) { } K3(int a3, int b3) : v3(100) { } int v3; }; template <class T3> int t3() { return T3({1, 2}).v3 - 2 + T3({3}).v3 - 1 + T3{1, 2}.v3 - 2 + T3({}).v3 - 0; } int go3() { return t3<K3>(); }
extern "C" int puts(const char *);
namespace a4 { template <char... c4> constexpr int operator""_m4() { puts(__PRETTY_FUNCTION__); return sizeof...(c4); } int operator""_k4(unsigned long long v4) { puts(__PRETTY_FUNCTION__); return v4; } } namespace b4 { int operator""_k4(unsigned long long v4) { puts(__PRETTY_FUNCTION__); return v4; } int operator""_k4(char v4) { puts(__func__); return v4; } int operator""_k4(const char *p4, decltype(sizeof 0) n4) { return n4; }
struct S4 { int v4 = 4_k4; int f4(int x4 = 5_k4) { return x4 + "ab"_k4; } }; template <class T4> T4 tf4() { return T4(7_k4); } constexpr int arr4 = 3; }
namespace a4 { int z4 = 6_k4; struct T4 { int w4 = 8_k4; }; } int go4() { b4::S4 s4; a4::T4 t4; int (*p4)(unsigned long long) = a4::operator""_k4; return s4.v4 - 4 + s4.f4() - 7 + b4::tf4<int>() - 7 + a4::z4 - 6 + t4.w4 - 8 + p4(3) - 3 + a4::operator""_m4<'1', '2'>() - 2 + a4::operator""_k4(9) - 9; }
extern "C" int puts(const char *); namespace n5 { struct S5 { }; int operator+(const S5 &, int) { puts(__PRETTY_FUNCTION__); return 1; } template <class T5> int operator-(const S5 &, T5) { puts(__PRETTY_FUNCTION__); return 2; } int operator""_q5(unsigned long long) { puts(__PRETTY_FUNCTION__); return 3; } template <char... c5> int operator""_r5() { puts(__PRETTY_FUNCTION__); return 4; } namespace { int operator*(S5, S5) { puts(__PRETTY_FUNCTION__); return 5; } } }
struct G5 { }; int operator+(G5, G5) { puts(__PRETTY_FUNCTION__); return [] { puts(__PRETTY_FUNCTION__); return 1; }(); } template <class T5> int operator/(G5, T5) { puts(__PRETTY_FUNCTION__); return 1; } int operator""_s5(unsigned long long) { puts(__PRETTY_FUNCTION__); return 3; } template <char... c5> int operator""_t5() { puts(__PRETTY_FUNCTION__); return 4; }
int go5() { using namespace n5; S5 s5; G5 g5; return s5 + 1 + (s5 - 'a') + 3_q5 + 12_r5 + s5 * s5 + (g5 + g5) + g5 / 2.5 + 1_s5 + 12_t5 - 1 - 2 - 3 - 4 - 5 - 1 - 1 - 3 - 4; }
int f6(bool) { return 1; } int f6(...) { return 2; } int g6(int (*)(int)) { return 1; } int g6(bool) { return 2; } int h6(int (*)(long)) { return 1; } int h6(...) { return 2; } int k6(float) { return 1; } int k6(...) { return 2; } struct S6 { template <class... T6> int m6(T6 &&...) const { return 1; } int m6(const bool &) { return 2; } };
int go6() { int z6 = 0; auto l6 = [](int a6) { return a6; }; auto c6 = [z6](int a6) { return a6 + z6; }; auto n6 = [](int a6) noexcept { return a6; }; S6 s6; const S6 cs6{}; return f6(l6) - 1 + f6(c6) - 2 + g6(l6) - 1 + g6(n6) - 1 + h6(l6) - 2 + k6(l6) - 2 + cs6.m6(l6) - 1 + f6([] { }) - 1; }
int f7(bool) { return 1; } int f7(...) { return 2; } int go7() { auto g7 = [](auto x7) { return x7; }; return f7(g7) - 2; }
int f8(int (*)(int)) { return 1; } int f8(void *) { return 2; } int f8(long) { return 3; } int go8() { auto g8 = [](auto x8) { return x8; }; auto l8 = [](int x8) { return x8; }; return f8(g8) - 1 + f8(l8) - 1; }
int g9(int (*)(int)) { return 1; } int g9(int (*)(int) noexcept) { return 2; } int go9() { auto l9 = [](int x9) { return x9; }; auto n9 = [](int x9) noexcept { return x9; }; return g9(l9) - 1 + g9(+n9) - 2 + g9(n9) * 0; }
struct B10 { int bm10 = 0; }; struct D10 : B10 { int dm10 = 0; }; struct G10 { G10(const D10 &) { } }; template <class T10> int t10() { if constexpr (requires { T10({1.5}); }) return 1; else return 0; } int go10() { return t10<G10>() + t10<D10>(); }
struct B11 { int bm11 = 0; }; struct D11 : B11 { int dm11 = 0; }; int f11(const D11 &) { return 1; } template <class T11> int t11(T11 x11) { if constexpr (requires { f11({x11}); }) return 1; else return 0; } int go11() { return t11(1.5) + t11(1) - 1; }
struct B12 { int a12, b12; }; struct D12 : B12 { int c12; }; struct E1_12 { }; struct F12 : E1_12, B12 { int c12; }; D12 g12[2] = {{1, 2, 3}, {{4, 5}, 6}}; int go12() { D12 d12[2] = {{1, 2, 3}, {4, 5, 6}}; D12 e12[] = {{{1, 2}, 3}, {4, 5, 6}}; F12 f12[2] = {{{}, 1, 2, 3}, {{}, {4, 5}, 6}}; static D12 s12[2] = {{1, 2, 3}, {4, 5}}; return d12[1].c12 - 6 + e12[1].b12 - 5 + f12[0].c12 - 3 + f12[1].c12 - 6 + g12[0].c12 - 3 + g12[1].c12 - 6 + s12[1].c12 + s12[1].b12 - 5; }
struct B13 { int a13, b13; }; struct D13 : B13 { int c13; }; int go13() { D13 d13[2] = {{1, 2, 3}, {4, 5, 6}}; return d13[1].c13 - 6; }
struct B14 { int a14, b14; }; struct D14 : B14 { int c14; }; struct H14 { D14 d14[2]; int k14; }; int go14() { H14 h14{{{1, 2, 3}, {4, 5, 6}}, 7}; return h14.d14[1].c14 - 6 + h14.k14 - 7; }
struct B15 { int a15, b15; }; struct D15 : B15 { int c15; }; int go15() { D15 *p15 = new D15[2]{{1, 2, 3}, {4, 5, 6}}; int r15 = p15[1].c15 - 6; delete[] p15; return r15; }
struct B16 { int a16, b16; }; struct D16 : B16 { int c16; }; D16 g16[2] = {{1, 2, 3}, {4, 5, 6}}; int go16() { return g16[1].c16 - 6; }
struct B17 { int a17, b17; B17() : a17(1), b17(2) { } B17(int x17, int y17) : a17(x17), b17(y17) { } }; struct D17 : B17 { int c17; }; int go17() { D17 d17[2] = {{{1, 2}, 3}, {{4, 5}, 6}}; D17 e17[2] = {{{}, 3}}; return d17[1].c17 - 6 + e17[0].b17 - 2 + e17[1].b17 - 2; }
struct B18 { int bm18 = 0; }; struct G18 { G18(long double) : v18(1) { } G18(const B18 &&) : v18(3) { } G18(int) : v18(5) { } int v18; }; int take18(G18 q18) { return q18.v18; } int rtake18(const G18 &q18) { return q18.v18; } int xtake18(G18 &&q18) { return q18.v18; }
int go18() { B18 b18; G18 g18(std::move(b18)); return take18(std::move(b18)) * 100 + rtake18(std::move(b18)) * 10 + xtake18(std::move(b18)) - 333 + g18.v18 - 3; }
struct B19 { int bm19 = 0; }; struct G19 { G19(B19 &&) : v19(3) { } G19(const B19 &) : v19(4) { } int v19; }; int xtake19(G19 &&q19) { return q19.v19; } int rtake19(const G19 &q19) { return q19.v19; } int go19() { B19 b19; const B19 cb19{}; return xtake19(static_cast<B19 &&>(b19)) - 3 + xtake19(b19) - 4 + rtake19(B19{}) - 3 + rtake19(cb19) - 4; }
struct G20 { template <class T20> G20(T20) : v20(4) { } G20(unsigned long) : v20(5) { } int v20; }; int take20(G20 q20) { return q20.v20; } int rtake20(const G20 &q20) { return q20.v20; } int go20() { return take20({1.5}) - 4 + rtake20({1.5}) - 4 + take20({1ul}) - 5; }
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
  printf(" = %d\n", go16());
  printf(" = %d\n", go17());
  printf(" = %d\n", go18());
  printf(" = %d\n", go19());
  printf(" = %d\n", go20());
}
