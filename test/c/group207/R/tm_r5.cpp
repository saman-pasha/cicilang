#include <type_traits>
extern "C" int printf(const char *, ...);
struct U1{ int n1; int a1; int f1() { return 6; } };
template<class A1> struct L1{ A1 v1; constexpr L1(const A1& x1):v1(x1){} };
int go1(){ L1<int U1::*> h1(&U1::n1); L1<int U1::*> k1(&U1::a1); U1 u1{3, 5}; return u1.*(h1.v1) * 10 + u1.*(k1.v1); }
struct U2{ int n2; int a2; }; typedef int U2::*PM2; struct L2 { PM2 v2; L2(const PM2 &x2) : v2(x2) { } };
int go2(){ L2 h2(&U2::n2); L2 k2(&U2::a2); PM2 z2 = &U2::n2; L2 m2(z2); U2 u2{3, 5}; return u2.*(h2.v2) * 10 + u2.*(k2.v2) + u2.*(m2.v2); }
struct U3{ int n3; int a3; }; struct L3 { int U3::*v3; L3(const int U3::*x3) { v3 = (int U3::*)x3; } };
int go3(){ L3 h3(&U3::n3); U3 u3{3, 5}; return u3.*(h3.v3); }
struct U4{ int n4; int a4; int f4() { return 6; } }; struct L4 { int (U4::*v4)(); int U4::*w4; L4(int (U4::*const &x4)(), int U4::*const &y4) : v4(x4), w4(y4) { } };
int go4(){ L4 h4(&U4::f4, &U4::n4); L4 k4(&U4::f4, &U4::a4); U4 u4{3, 5}; return (u4.*(h4.v4))() * 10 + u4.*(h4.w4) + u4.*k4.w4; }
struct U5{ int n5; int a5; }; typedef int U5::*PM5; struct L5 { PM5 v5; L5(const PM5 &x5) : v5(x5) { } };
int go5(){ PM5 z5 = &U5::a5; L5 m5(z5); U5 u5{3, 5}; return u5.*(m5.v5); }
struct U6{ int n6; int a6; }; typedef int U6::*PM6; struct L6 { PM6 v6; L6(const PM6 x6) : v6(x6) { } };
int go6(){ L6 m6(&U6::a6); U6 u6{3, 5}; return u6.*(m6.v6); }
struct U7{ int n7; int a7; }; typedef int U7::*PM7; struct L7 { PM7 v7; L7(const PM7 &x7) : v7(x7) { } };
int go7(){ L7 m7(&U7::a7); U7 u7{3, 5}; return u7.*(m7.v7); }
struct U8{ int n8; int a8; }; typedef int U8::*PM8; int f8(const PM8 &x8) { U8 u8{3, 5}; return u8.*x8; } int g8(PM8 &&x8) { U8 u8{3, 5}; return u8.*x8; } 
int go8(){ return f8(&U8::a8) + g8(&U8::n8); }
struct U9{ int n9; int a9; }; typedef int U9::*PM9; struct K9 { int f9(const PM9 &x9) { U9 u9{3, 5}; return u9.*x9; } };
int go9(){ return K9().f9(&U9::a9); }
struct U10 { int n10; int a10; int f10(); }; using P10 = int U10::*; using C10 = int U10::*const; using V10 = int U10::*volatile; typedef const P10 D10;
static_assert(std::is_const_v<C10> && !std::is_const_v<P10> && std::is_const_v<D10> && std::is_same_v<std::remove_const_t<C10>, P10> && std::is_same_v<D10, C10> && std::is_volatile_v<V10> && std::is_same_v<std::add_const_t<P10>, C10> && std::is_same_v<std::remove_cv_t<const V10>, P10> && std::is_member_object_pointer_v<C10>);
template <class T10> int f10(const T10 &) { return std::is_const_v<T10>; } template <class T10> int g10(T10 &) { return std::is_const_v<T10>; } template <class T10> int h10(T10) { return std::is_const_v<T10>; }
int go10() { C10 c10 = &U10::n10; P10 p10 = c10; auto a10 = c10; decltype(auto) b10 = c10; const auto d10 = p10; auto &e10 = c10; static_assert(std::is_same_v<decltype(a10), P10> && std::is_same_v<decltype(b10), C10> && std::is_same_v<decltype(d10), C10> && std::is_same_v<decltype(e10), C10 &>); p10 = &U10::a10; return f10(c10) * 8 + g10(c10) * 4 + h10(c10) * 2 + g10(p10) + (p10 != c10) * 16; }
struct U11 { int n11; int a11; int f11(); }; using P11 = int U11::*; using C11 = int U11::*const;
int go11() { C11 c11 = &U11::n11; auto a11 = c11; static_assert(std::is_same_v<decltype(a11), P11>); return 0; }
struct U12 { int n12; int a12; int f12(); }; using P12 = int U12::*; using C12 = int U12::*const;
int go12() { C12 c12 = &U12::n12; decltype(auto) b12 = c12; static_assert(std::is_same_v<decltype(b12), C12>); return 0; }
struct U13 { int n13; int a13; int f13(); }; using P13 = int U13::*; using C13 = int U13::*const;
int go13() { C13 c13 = &U13::n13; P13 p13 = c13; const auto d13 = p13; static_assert(std::is_same_v<decltype(d13), C13>); return 0; }
struct U14 { int n14; int a14; int f14(); }; using P14 = int U14::*; using C14 = int U14::*const;
int go14() { C14 c14 = &U14::n14; auto &e14 = c14; static_assert(std::is_same_v<decltype(e14), C14 &>); return 0; }
typedef int *const CP15; typedef const int CI15; struct A15 { int k15; }; typedef const A15 CA15; template <class T15> int f15(T15) { return std::is_const_v<T15>; } template <class T15> struct W15 { W15(T15) { } static const int c15 = std::is_const_v<T15>; };
int go15() { int k15 = 3; CP15 c15 = &k15; auto a15 = c15; a15 = nullptr; CI15 i15 = 4; auto j15 = i15; j15++; CA15 x15{5}; auto y15 = x15; y15.k15++; static_assert(std::is_same_v<decltype(a15), int *> && std::is_same_v<decltype(j15), int> && std::is_same_v<decltype(y15), A15>); W15 w15(c15); W15 v15(i15); auto l15 = [=] { return c15; }; auto m15 = l15(); m15 = nullptr; return f15(c15) + f15(i15) + f15(x15) + w15.c15 + v15.c15 + y15.k15 + j15; }
struct U16 { int n16; int a16; int f16(); }; using P16 = int U16::*; using C16 = int U16::*const; using V16 = int U16::*volatile; typedef const P16 D16;
int go16() { return std::is_const_v<C16> + 2 * std::is_const_v<P16> + 4 * std::is_const_v<D16> + 8 * std::is_same_v<std::remove_const_t<C16>, P16> + 16 * std::is_same_v<D16, C16> + 32 * std::is_volatile_v<V16> + 64 * std::is_same_v<std::add_const_t<P16>, C16> + 128 * std::is_same_v<std::remove_cv_t<const V16>, P16>; }
struct U17 { int n17; int a17; int f17(); }; using P17 = int U17::*; using C17 = int U17::*const;
template <class T17> int f17(const T17 &) { return std::is_const_v<T17>; } template <class T17> int g17(T17 &) { return std::is_const_v<T17>; } template <class T17> int h17(T17) { return std::is_const_v<T17>; }
int go17() { C17 c17 = &U17::n17; P17 p17 = &U17::a17; return f17(c17) * 8 + g17(c17) * 4 + h17(c17) * 2 + g17(p17) + f17(p17) * 16 + h17(p17) * 32 + (p17 != c17) * 64; }
struct U18 { int n18; int a18; int f18(); }; using P18 = int U18::*; using C18 = int U18::*const;
int go18() { C18 c18 = &U18::n18; P18 p18 = c18; auto a18 = c18; decltype(auto) b18 = c18; const auto d18 = p18; auto &e18 = c18; return std::is_same_v<decltype(a18), P18> + 2 * std::is_same_v<decltype(b18), C18> + 4 * std::is_same_v<decltype(d18), C18> + 8 * std::is_same_v<decltype(e18), C18 &> + 16 * std::is_same_v<decltype(p18), P18> + std::is_member_object_pointer_v<C18> * 32; }
template <class T19> int g19(T19 &) { return std::is_const_v<T19>; } struct U19 { int n19; }; 
int go19() { int k19; int *const p19 = &k19; const int i19 = 2; int U19::*const c19 = &U19::n19; return g19(p19) + g19(i19) * 2; }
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
}
