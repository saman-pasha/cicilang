#include <string>
#include <utility>
extern "C" int printf(const char *, ...);
struct G1 { static int f1(const long double &) { return 1; } static int f1(int) { return 2; } template <class T1> static int f1(const T1 &) { return 3; } static int f1(const char16_t &) { return 4; } };
int go1() { printf("%d\n", G1::f1("str")); return 0; }
struct B2 { int bm2 = 0; }; struct D2 : B2 { int dm2 = 0; }; B2 b2;
struct G2 { static int f2(const B2 &) { return 1; } static int f2(B2 &&) { return 2; } }; struct H2 { static int f2(...) { return 99; } }; struct I2 { static int f2(B2) { return 3; } }; struct J2 { static int f2(bool) { return 4; } template <class T2> static int f2(T2) { return 5; } };
int go2() { return G2::f2(std::move(b2)) - 2; }
struct B3 { int bm3 = 0; }; B3 b3; int f3(...) { return 99; } int go3() { return f3(std::move(b3)) - 99; }
struct B4 { int bm4 = 0; }; B4 b4; int f4(B4) { return 3; } int go4() { return f4(std::move(b4)) - 3; }
struct B5 { int bm5 = 0; }; B5 b5; template <class T5> int f5(T5) { return 3; } int go5() { return f5(std::move(b5)) - 3; }
struct B6 { int bm6 = 0; }; B6 b6; template <class T6> int f6(const T6 &) { return 3; } int go6() { return f6(std::move(b6)) - 3; }
struct B7 { int bm7 = 0; }; B7 b7; int f7(const B7 &) { return 3; } int go7() { return f7(std::move(b7)) - 3; }
struct B8 { int bm8 = 0; }; int f8(B8) { return 3; } int go8() { B8 b8; return f8(std::move(b8)) - 3; }
struct B9 { int bm9; }; B9 b9; int f9(B9) { return 3; } int go9() { B9 c9 = std::move(b9); return f9(std::move(b9)) - 3 + c9.bm9; }
int k10 = 3; int f10(int x10) { return x10; } int go10() { int j10 = std::move(k10); return f10(std::move(k10)) - 3 + f10(std::move(j10)) - 3; }
struct B11 { std::string s11 = "a"; }; B11 b11; int f11(B11 x11) { return x11.s11.size(); } int go11() { return f11(std::move(b11)) - 1; }
enum E12 { e0_12 = 2 }; E12 g12 = e0_12; E12 a12[2] = {e0_12, e0_12}; int f12(E12 x12) { return x12; } struct T12 { E12 e12; int f2_12(E12 x12) { return x12; } int goo12() { return f2_12(std::move(e12)); } }; int go12() { T12 t12{e0_12}; return f12(std::move(g12)) - 2 + f12(std::move(a12[1])) - 2 + t12.goo12() - 2 + f12(std::move(t12.e12)) - 2; }
struct B13 { int bm13 = 0; }; B13 b13; struct T13 { B13 b13; B13 arr13[2]; }; T13 t13; int f13(B13) { return 3; } int g13(int, B13) { return 4; } int go13() { B13 *p13 = &b13; return f13(std::move(t13.b13)) - 3 + f13(std::move(*p13)) - 3 + g13(1, std::move(t13.arr13[1])) - 4; }
struct Z14 { explicit Z14(int) { } template <class T14> Z14(T14 *) { } Z14() { } operator double &() { static double q14; return q14; } }; short so14 = 1;
struct G14 { static int f14(const long &&, unsigned) { return 1; } template <class T14> static int f14(T14 a14, char16_t) { return 2; } static int f14(unsigned &&, const Z14 &&) { return 4; } template <class T14> static int f14(const T14 & a14, unsigned &&) { return 5; } };
int go14() { printf("%d\n", []<class Q14>(Q14) { if constexpr (requires { Q14::f14(so14, 1ll); }) return Q14::f14(so14, 1ll); else return -1; }(G14{})); return 0; }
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
}
