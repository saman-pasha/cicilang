#include <type_traits>
extern "C" int printf(const char *, ...);
struct N1 { N1() = default; N1(const N1 &) = delete; };
int go1() { N1 n1; auto l1 = [n1] { }; auto m1 = [=] { (void)n1; }; auto k1 = [&n1] { }; auto j1 = [x1 = n1] { }; }
struct N2 { N2() = default; N2(N2 &&) = default; }; struct M2 { N2 n2; };
int go2() { N2 n2; M2 m2; auto l2 = [n2] { }; auto k2 = [m2] { }; auto j2 = [x2 = N2()] { }; }
struct K3 { int v3; static int s3; static int t3; static int f3() { return K3::v3; } static int g3() { return v3; } static int h3(int a3 = K3::v3) { return sizeof(K3::v3) + sizeof(v3); } int m3(); static int n3() { return K3::m3(); } };
int K3::s3 = K3::v3; int K3::t3 = K3::m3();
struct D3 : K3 { static int a3() { return K3::v3 + v3; } static int b3; }; int D3::b3 = K3::v3; int z3 = K3::v3 + sizeof(K3::v3); int *p3 = &K3::v3;
int go3() { int q3 = K3::v3; return K3::m3(); }
struct B0_4 { struct In4 { static int v4; }; typedef In4 TI4; enum E4 { a4, b4 }; }; struct D4 : B0_4 { }; int a4 = D4::In4::v4, b4 = D4::TI4::v4, c4 = D4::a4, d4 = D4::E4::b4, e4 = D4::E4::z4, f4 = D4::B0_4::In4::v4; int go4() { return D4::None4::v4; }
namespace n5 { struct A5 { }; class B5 : private A5 { A5 a5; friend class FB5; }; class FB5 : B5 { A5 a5; }; struct C5 : B5 { using AA5 = ::n5::A5; AA5 a5; }; struct D5 : C5 { A5 a5; }; }
struct A5 { }; struct H5 : n5::B5 { n5::A5 x5; };
int go5() { }
struct S6 { }; template <class T6> using RC6 = __remove_const(T6); template <class T6> using RV6 = __remove_volatile(T6); template <class T6> using RR6 = __remove_restrict(T6);
static_assert(__is_same(RC6<const int>, int) && __is_same(RC6<const volatile S6>, volatile S6) && __is_same(RC6<int *const>, int *) && __is_same(RC6<const int *>, const int *));
static_assert(__is_same(RV6<volatile int>, int) && __is_same(RV6<const volatile S6>, const S6) && __is_same(RV6<int *volatile>, int *) && __is_same(RV6<volatile int *>, volatile int *) && __is_same(RV6<int>, int));
static_assert(__is_same(RR6<int *__restrict>, int *) && __is_same(RR6<int>, int) && __is_same(RR6<const int>, const int)); typedef const S6 CS6; static_assert(__is_same(RC6<CS6>, S6) && __is_same(RV6<CS6>, const S6));
int go6() { }
template <class T7> int k7(T7 &&) { return __is_array(__remove_reference(T7)); }
int go7() { return k7("abc"); }
typedef volatile int VI8; static_assert(std::is_same_v<std::remove_volatile_t<VI8>, int> && std::is_same_v<std::remove_volatile_t<const volatile std::integral_constant<int, 1>>, const std::integral_constant<int, 1>>);
int go8() { }
struct NT9 { int x9; private: int y9; }; template <NT9 n9> struct A9 { };
struct P1_9 { mutable int x9; }; template <P1_9 n9> struct A1_9 { };
struct P2_9 { int &&r9; }; template <P2_9 n9> struct A2_9 { };
struct P3_9 { NT9 n9; }; template <P3_9 n9> struct A3_9 { };
struct P4_9 : NT9 { }; template <P4_9 n9> struct A4_9 { };
struct P5_9 : private P1_9 { }; template <P5_9 n9> struct A5_9 { };
struct P6_9 { ~P6_9(); }; template <P6_9 n9> struct A6_9 { };
struct P7_9 { virtual void f9(); }; template <P7_9 n9> struct A7_9 { };
struct P8_9 { int a9[2]; double d9; const int *p9; constexpr P8_9(int x9) : a9{x9, x9}, d9(1), p9(nullptr) { } }; template <P8_9 n9> struct A8_9 { static constexpr int k9 = n9.a9[1]; };
class P9_9 { int z9; }; template <P9_9 n9> void f9_9(); template <P9_9 n9> int v9_9 = 1; template <P9_9 n9> using u9_9 = int;
struct Q1_9; template <Q1_9 n9> struct B1_9 { }; template <class T9, NT9 n9> struct B2_9 { }; template <int &&r9> struct B3_9 { }; template <void v9> struct B4_9 { }; template <int a9[2]> struct B5_9 { }; template <int f9(int)> struct B6_9 { }; union U1_9 { int a9; double b9; }; template <U1_9 u9> struct B7_9 { };
int go9() { return A8_9<P8_9(3)>::k9 + A8_9<5>::k9 - 8; }
struct NT10 { int x10; private: int y10; }; template <NT10 n10> struct A10 { };
struct P1_10 { mutable int x10; }; template <P1_10 n10> struct A1_10 { };
struct P2_10 { int &&r10; }; template <P2_10 n10> struct A2_10 { };
struct P3_10 { NT10 n10; }; template <P3_10 n10> struct A3_10 { };
struct P4_10 : NT10 { }; template <P4_10 n10> struct A4_10 { };
struct P5_10 : private P1_10 { }; template <P5_10 n10> struct A5_10 { };
struct P6_10 { ~P6_10(); }; template <P6_10 n10> struct A6_10 { };
struct P7_10 { virtual void f10(); }; template <P7_10 n10> struct A7_10 { };
struct P8_10 { int a10[2]; double d10; const int *p10; constexpr P8_10(int x10) : a10{x10, x10}, d10(1), p10(nullptr) { } }; template <P8_10 n10> struct A8_10 { static constexpr int k10 = n10.a10[1]; };
class P9_10 { int z10; }; template <P9_10 n10> void f9_10(); template <P9_10 n10> int v9_10 = 1; template <P9_10 n10> using u9_10 = int;
struct Q1_10; template <Q1_10 n10> struct B1_10 { }; template <class T10, NT10 n10> struct B2_10 { }; template <int &&r10> struct B3_10 { }; template <void v10> struct B4_10 { }; template <int a10[2]> struct B5_10 { }; template <int f10(int)> struct B6_10 { }; union U1_10 { int a10; double b10; }; template <U1_10 u10> struct B7_10 { };
int go10() { return A8_10<P8_10(3)>::k10 + A8_10<5>::k10 - 8; }
template <double d11> struct A11 { }; template <class T11, T11 v11> struct B11 { }; typedef float F11; template <F11 f11> int g11(); template <long double> struct C11 { }; enum class E11 { a11 }; template <E11 e11> struct D11 { }; template <decltype(nullptr) n11> struct G11 { }; struct S11 { int m11; }; template <int S11::*p11> struct H11 { }; template <const S11 &r11> struct I11 { }; template <const S11 *p11> struct J11 { }; template <auto x11> struct K11 { };
int go11() { D11<E11::a11> d11; G11<nullptr> g11; H11<&S11::m11> h11; K11<1> k11; }
template <const char *S12> struct A12 { }; int go12() { A12<"abc"> a12; }
int main() { return 0; }
