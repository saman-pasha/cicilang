#include <concepts>
extern "C" int printf(const char *, ...);
template <class T1> int f1(T1 a1, char16_t) { return 2; } template <class T1> int f1(const T1 & a1, unsigned &&) { return 5; } short so1 = 1;
int go1() { return f1(so1, 1ll); }
template <class T2> int f2(T2 a2, char16_t) { return 2; } template <class T2> int f2(const T2 & a2, unsigned) { return 5; } short so2 = 1;
int go2() { return f2(so2, 1ll); }
template <class T3> int f3(T3 a3, char16_t) { return 2; } template <class T3> int f3(T3 a3, unsigned) { return 5; } short so3 = 1;
int go3() { return f3(so3, 1ll); }
template <class T4> int f4(T4 a4, char16_t) { return 2; } template <class T4> int f4(T4 a4, unsigned &&) { return 5; } short so4 = 1;
int go4() { return f4(so4, 1ll); }
template <class T5> int f5(T5 a5) { return 2; } template <class T5> int f5(const T5 & a5) { return 5; } short so5 = 1;
int go5() { return f5(so5); }
struct G6 { template <class T6> static int f6(T6 a6, char16_t) { return 2; } template <class T6> static int f6(const T6 & a6, unsigned &&) { return 5; } }; short so6 = 1;
int go6() { return G6::f6(so6, 1ll); }
struct G7 { template <class T7> static int f7(T7 a7, char16_t) { return 2; } template <class T7> static int f7(const T7 & a7, unsigned) { return 5; } }; short so7 = 1;
int go7() { return G7::f7(so7, 1ll); }
struct G8 { template <class T8> static int f8(T8 a8, char16_t) { return 2; } template <class T8> static int f8(T8 a8, unsigned) { return 5; } }; short so8 = 1;
int go8() { return G8::f8(so8, 1ll); }
struct G9 { template <class T9> static int f9(T9 a9, char16_t) { return 2; } template <class T9> static int f9(T9 a9, unsigned &&) { return 5; } }; short so9 = 1;
int go9() { return G9::f9(so9, 1ll); }
struct G10 { template <class T10> static int f10(T10 a10) { return 2; } template <class T10> static int f10(const T10 & a10) { return 5; } }; short so10 = 1;
int go10() { return G10::f10(so10); }
struct G11 { template <class T11> static int f11(T11 a11, char16_t) { return 2; } template <class T11> static int f11(const T11 & a11, unsigned &&) { return 5; } }; short so11 = 1;
int go11() { return G11::f11(so11, 1ll); }
struct G2_12 { static int f12(const char *) { return 1; } static int f12(...) { return 99; } }; 
int go12() { return G2_12::f12({1}); }
template <class T13> int f13(T13) { return 1; } template <std::integral T13> int f13(const T13 &) { return 2; }
int go13() { return f13(1); }
template <class T14> int f14(T14 &&) { return 1; } template <std::integral T14> int f14(T14) { return 2; }
int go14() { return f14(1); }
template <class T15, class U15> int f15(T15, U15) { return 1; } template <std::integral T15, class U15> int f15(U15, T15) { return 2; }
int go15() { return f15(1, 2); }
struct B16 { }; int f16(B16 *) { return 4; } int f16(const B16 *) { return 5; } int go16() { return f16(nullptr) * 10 + f16(0) - 44; }
struct B17 { }; struct D17 : B17 { }; int f17(int, B17 *) { return 4; } int f17(long, const B17 *) { return 5; } D17 d17; int go17() { return f17(1l, &d17); }
struct P18 { int x18, y18; }; struct C18 { int k18; C18(int a18) : k18(a18) { } C18(int a18, int b18) : k18(a18 + b18) { } }; int b18(P18) { return 1; } int b18(C18) { return 2; } int go18() { return b18({1}); }
struct B19 { int bm19 = 0; }; struct S19 { S19() { } S19(int) { } S19(const char *) { } }; int f19(B19) { return 4; } int f19(S19) { return 6; } int go19() { return f19({1}); }
struct B20 { int bm20 = 0; }; struct S20 { S20() { } S20(int) { } S20(const char *) { } }; struct G20 { static int f20(B20) { return 4; } static int f20(S20) { return 6; } static int f20(...) { return 99; } }; int go20() { return G20::f20({1}); }
struct B21 { int bm21 = 0; }; struct S21 { S21() { } S21(int) { } S21(const char *) { } }; struct G21 { static int f21(B21) { return 4; } static int f21(S21) { return 6; } static int f21(const int *const *const &) { return 1; } static int f21(decltype(nullptr)) { return 3; } template <class T21> requires (sizeof(T21) > 1) static int f21(const T21 &) { return 5; } }; int go21() { return G21::f21({1}); }
int main() { return 0; }
