#include <concepts>
#include <initializer_list>
#include <type_traits>
extern "C" int printf(const char *, ...);
struct M1 { int a1; constexpr M1(int x1) : a1(x1) {} }; constexpr M1 d1({6}); M1 e1({6}); M1 f1{{6}}; int g1(int x1) { return x1; } int go1() { constexpr M1 d1_1({6}); M1 e1_1({6}); return g1({6}) + M1({6}).a1; }
struct M2 { int a2; constexpr M2(int x2) : a2(x2) {} }; int go2() { constexpr M2 d1_2({6}); return d1_2.a2; }
struct M3 { int a3; constexpr M3(int x3) : a3(x3) {} }; int go3() { static constexpr M3 d1_3({6}); const M3 d2_3({6}); return d1_3.a3; }
struct M4 { int a4; constexpr M4(int x4) : a4(x4) {} }; constexpr M4 d4({6}); int go4() { return 0; }
enum E5 { e0_5 }; struct G5 { static int f5(const E5 &) { return 1; } static int f5(...) { return 99; } template <class T5> static int f5(T5 *) { return 2; } }; struct G2_5 { static int f5(int) { return 1; } static int f5(...) { return 99; } };
int go5() { return G2_5::f5({1}) - 1; }
struct G2_6 { static int f6(const char *) { return 1; } static int f6(...) { return 99; } }; template <class Q6> int g6(Q6) { if constexpr (requires { Q6::f6({1}); }) return 1; else return 0; }
int go6() { return g6(G2_6{}); }
template <class T7> int f7(T7) { return 1; } template <class T7> requires std::is_integral_v<T7> int f7(T7) { return 2; }
template <class T7> int g7(T7) { return 1; } template <std::integral T7> int g7(T7) { return 2; } template <std::signed_integral T7> int g7(T7) { return 3; }
int h7(auto) { return 1; } int h7(std::integral auto) { return 2; }
template <class T7> int k7(const T7 &) { return 1; } template <std::integral T7> int k7(const T7 &) { return 2; }
template <class T7, class U7> int m7(T7, U7) { return 1; } template <std::integral T7, class U7> int m7(T7, U7) { return 2; } template <class A7, class B7> int q7(A7 *, B7) { return 1; } template <class X7, class Y7> requires std::integral<Y7> int q7(X7 *, Y7) { return 2; }
template <class T7> int n7(T7) { return 1; } template <std::integral U7> int n7(U7) { return 2; }
int go7() { int i7 = 0; return f7(1) * 1 - 2 + g7(1) - 3 + g7(1u) - 2 + h7(1) - 2 + h7(1.5) - 1 + k7(i7) - 2 + m7(1, 2.5) - 2 + q7(&i7, 1) - 2 + q7(&i7, 1.5) - 1 + n7(1) - 2; }
template <class T8, class U8> int f8(T8, U8) { return 1; } template <std::integral T8> int f8(T8, auto) { return 2; }
int go8() { return f8(1, 2) - 2; }
struct B9 { }; int f9(int, B9 *) { return 4; } int f9(long, const B9 *) { return 5; } int go9() { return f9(1l, nullptr); }
struct B10 { }; int f10(int, B10 *) { return 4; } int f10(long, const B10 *) { return 5; } int go10() { return f10(1l, 0); }
struct B11 { }; int f11(int, B11 *) { return 4; } template <class T11> int f11(T11, const B11 *) { return 5; } int go11() { return f11(1l, nullptr); }
struct P12 { int x12, y12; }; struct C12 { int k12; C12(int a12) : k12(a12) { } C12(int a12, int b12) : k12(a12 + b12) { } }; struct I12 { int n12; I12(std::initializer_list<int> l12) : n12((int)l12.size()) { } I12(int, int) : n12(-1) { } }; struct Dd12 { Dd12() = default; int z12 = 7; Dd12(int) { } };
int a12(int) { return 1; } int a12(P12) { return 2; } int b12(P12) { return 1; } int b12(C12) { return 2; } int c12(std::initializer_list<int>) { return 1; } int c12(P12) { return 2; } int c12(int) { return 3; } int d12(long) { return 1; } int d12(const int &) { return 2; } int e12(I12) { return 1; } int e12(long) { return 2; } int f12(const int (&)[2]) { return 1; } int f12(const int (&)[3]) { return 2; } int g12(Dd12) { return 1; } int h12(int &&) { return 1; } int h12(const int &) { return 2; }
int go12() { return a12({1}) - 1 + a12({1, 2}) - 2 + a12({}) * 0 + c12({1}) - 1 + c12({1, 2}) - 1 + c12({}) * 0 + d12({1}) - 2 + e12({1}) - 2 + e12({1, 2}) - 1 + f12({1, 2}) - 1 + f12({1, 2, 3}) - 2 + g12({}) - 1 + g12({1}) - 1 + h12({1}) - 1; }
struct P13 { int x13, y13; }; int a13(int) { return 1; } int a13(P13) { return 2; } int go13() { return a13({}); }
struct P14 { int x14, y14; }; int c14(std::initializer_list<int>) { return 1; } int c14(P14) { return 2; } int c14(int) { return 3; } int go14() { return c14({}); }
struct P15 { int x15, y15; }; struct Q15 { P15 p15; int z15; }; int q15(Q15) { return 1; } int q15(...) { return 2; } int r15(P15) { return 1; } int r15(const Q15 &) { return 2; } template <class T15> int s15(T15) { return 1; } int s15(P15) { return 2; } template <class T15> int t15(T15 *) { return 1; } int t15(int) { return 2; } struct M15 { int f15(P15) { return 1; } int f15(Q15) { return 2; } static int g15(P15, int) { return 3; } static int g15(int, int) { return 4; } };
int go15() { M15 m15; return q15({{1, 2}, 3}) - 1 + q15({1, 2, 3}) - 1 + r15({1, 2, 3}) - 2 + s15({1, 2}) - 2 + t15({1}) - 2 + m15.f15({{1, 2}, 3}) - 2 + M15::g15({1}, 2) - 4 + M15::g15({1, 2}, 2) - 3; }
struct X16 { operator int() const { return 1; } operator const char *() const { return ""; } };
struct G16 { static int f16(bool, double) { return 1; } static int f16(int **, int) { return 3; } };
int go16() { printf("%d\n", []<class Q16>(Q16) { if constexpr (requires { Q16::f16(X16{}, u'a'); }) return Q16::f16(X16{}, u'a'); else return -1; }(G16{})); return 0; }
struct X17 { operator int() const { return 1; } operator const char *() const { return ""; } }; int f17(bool) { return 0; } bool g17() { return X17{}; } int go17() { X17 x17; bool b17 = x17; return f17(X17{}) + f17(x17) + (b17 ? 0 : 1); }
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
}
