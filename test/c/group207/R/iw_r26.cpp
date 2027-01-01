#include <string_view>
#include <type_traits>
#include <utility>
extern "C" int printf(const char *, ...);
consteval unsigned f1(std::string_view s1) { return s1.size(); } int go1() { return f1("green") - 5; }
consteval unsigned f2(std::string_view s2) { unsigned h2 = 1; for (char c2 : s2) h2 += c2; return h2; } int go2() { return f2("a") - 98; }
consteval unsigned f3(std::string_view s3) { unsigned h3 = 1; for (char c3 : s3) h3 = h3 * 31u + c3; return h3; } int go3() { return f3("a") - 128; }
consteval unsigned f4(std::string_view s4) { unsigned h4 = 1; for (char c4 : s4) h4 = h4 * 31u; return h4; } int go4() { return f4("aaaaaaaaaaaaaaaaa") == 0; }
consteval unsigned f5(const char *s5) { unsigned h5 = 1; for (; *s5; ++s5) { h5 ^= static_cast<unsigned char>(*s5); h5 *= 31u; } return h5; }
int go5() { return f5("green") == 2873104428u ? 0 : 1; }
consteval unsigned f6(int n6) { unsigned h6 = 1; for (int i6 = 0; i6 < n6; i6++) { h6 *= 31u; } return h6; }
int go6() { return f6(40) == 0; }
struct S7 { int a7; constexpr S7(int x7) : a7(x7 * 2) { } }; consteval int f7(S7 s7, int k7) { return s7.a7 + k7; } struct P7 { int x7, y7; }; consteval P7 g7(S7 s7) { return {s7.a7, 1}; } consteval S7 h7(P7 p7) { return S7(p7.x7); }
int go7() { constexpr S7 t7(4); return f7(5, 1) + f7(t7, 2) + g7(3).x7 + h7({2, 3}).a7 - 11 - 10 - 6 - 4; }
consteval unsigned f8(std::string_view s8) { return s8.size(); } int go8() { return f8("green") - 5; }
struct S9 { int a9; constexpr S9(int x9) : a9(x9 * 2) { } }; consteval int f9(S9 s9, int k9) { return s9.a9 + k9; } struct P9 { int x9, y9; }; consteval P9 g9(S9 s9) { return {s9.a9, 1}; } consteval S9 h9(P9 p9) { return S9(p9.x9); }
int go9() { constexpr S9 t9(4); return f9(5, 1) + f9(t9, 2) + g9(3).x9 + h9({2, 3}).a9 - 11 - 10 - 6 - 4; }
template <class D10> struct Counted10 { static inline int n10 = 0; Counted10() { ++n10; } Counted10(const Counted10 &) { ++n10; } ~Counted10() { --n10; } }; template <class D10> struct Cmp10 { };
struct V10 : Cmp10<V10>, Counted10<V10> { int a10; V10(int x10) : a10(x10) {} }; int go10() { V10 a10(1); V10 c10 = a10; return c10.a10 + Counted10<V10>::n10 - 3; }
struct E1_11 { }; struct E2_11 { int k11() { return 2; } E2_11() { } E2_11(const E2_11 &) { } }; struct V11 : E1_11, E2_11 { int a11; V11(int x11) : E1_11(), E2_11(), a11(x11) { } V11(const V11 &o11) : E1_11(o11), E2_11(o11), a11(o11.a11) { } }; struct W11 : V11 { W11() : V11(3) { } }; int go11() { V11 a11(1); V11 b11 = a11; W11 w11, x11 = w11; return b11.a11 + b11.k11() + x11.a11 - 6; }
template <class T12, class = void> struct P12 : std::false_type {};
template <class T12> struct P12<T12, std::void_t<decltype(std::declval<T12>() + std::declval<T12>())>> : std::true_type {};
int go12() { printf("%d%d\n", P12<int*>::value, P12<int>::value); return 0; }
template <class T13, class = void> struct P13 : std::false_type {};
template <class T13> struct P13<T13, std::void_t<decltype(std::declval<T13>() * std::declval<T13>())>> : std::true_type {};
template <class T13, class = void> struct Q13 : std::false_type {};
template <class T13> struct Q13<T13, std::void_t<decltype(std::declval<T13>() % std::declval<T13>())>> : std::true_type {};
template <class T13, class = void> struct N13 : std::false_type {};
template <class T13> struct N13<T13, std::void_t<decltype(-std::declval<T13>())>> : std::true_type {};
template <class T13, class U13, class = void> struct A13 : std::false_type {};
template <class T13, class U13> struct A13<T13, U13, std::void_t<decltype(std::declval<T13>() + std::declval<U13>())>> : std::true_type {};
template <class T13, class = void> struct D13 : std::false_type {};
template <class T13> struct D13<T13, std::void_t<decltype(*std::declval<T13>())>> : std::true_type {};
template <class T13> concept Add13 = requires(T13 a13) { a13 + a13; };
int go13() { printf("%d%d%d %d%d %d%d %d %d %d\n", P13<int*>::value, Q13<double>::value, N13<int*>::value, A13<int*, double>::value, A13<int*, int>::value, D13<int>::value, D13<int*>::value, Add13<int*>, Add13<int>, P13<int>::value); return 0; }
template <class...> using vt14 = void; template <class T14> T14 &&dv14() noexcept; struct F14 { static constexpr bool value = false; }; struct Tr14 { static constexpr bool value = true; }; template <class T14> T14 dw14() noexcept;
template <class T14, class = void> struct P14 : F14 {}; template <class T14> struct P14<T14, vt14<decltype(dv14<T14>() + dv14<T14>())>> : Tr14 {};
template <class T14, class = void> struct Q14 : F14 {}; template <class T14> struct Q14<T14, vt14<decltype(dv14<T14>() % dv14<T14>())>> : Tr14 {};
template <class T14, class = void> struct R14 : F14 {}; template <class T14> struct R14<T14, vt14<decltype(dw14<T14>() + dw14<T14>())>> : Tr14 {};
template <class T14, class = void> struct S14 : F14 {}; template <class T14> struct S14<T14, vt14<decltype(T14() + T14())>> : Tr14 {};
template <class T14, class = void> struct U14 : F14 {}; template <class T14> struct U14<T14, vt14<decltype(dv14<T14>() + 1.5)>> : Tr14 {};
template <class T14> auto pf14(T14 t14) -> decltype(t14 + t14) { return t14; } int pf14(...) { return 7; }
int go14() { int *p14 = 0; printf("%d %d %d %d %d %d %d\n", P14<int*>::value, Q14<double>::value, R14<int*>::value, S14<int*>::value, U14<int*>::value, U14<int>::value, pf14(p14)); return 0; }
template <class...> using vt15 = void; template <class T15> T15 &&dv15() noexcept; struct F15 { static constexpr bool value = false; }; struct Tr15 { static constexpr bool value = true; };
template <class T15, class = void> struct P15 : F15 {}; template <class T15> struct P15<T15, vt15<decltype(dv15<T15>() + dv15<T15>())>> : Tr15 {};
int go15() { return P15<int*>::value * 2 + P15<int>::value - 1; }
template <class...> using vt16 = void; template <class T16> T16 &&dv16() noexcept; struct F16 { static constexpr bool value = false; }; struct Tr16 { static constexpr bool value = true; }; template <class T16> T16 dw16() noexcept;
template <class T16, class = void> struct P16 : F16 {}; template <class T16> struct P16<T16, vt16<decltype(dv16<T16>() + dv16<T16>())>> : Tr16 {};
template <class T16, class = void> struct Q16 : F16 {}; template <class T16> struct Q16<T16, vt16<decltype(dv16<T16>() % dv16<T16>())>> : Tr16 {};
template <class T16, class = void> struct R16 : F16 {}; template <class T16> struct R16<T16, vt16<decltype(dw16<T16>() + dw16<T16>())>> : Tr16 {};
template <class T16, class = void> struct S16 : F16 {}; template <class T16> struct S16<T16, vt16<decltype(T16() + T16())>> : Tr16 {};
template <class T16, class = void> struct U16 : F16 {}; template <class T16> struct U16<T16, vt16<decltype(dv16<T16>() + 1.5)>> : Tr16 {};
template <class T16> auto pf16(T16 t16) -> decltype(t16 + t16) { return t16; } int pf16(...) { return 7; }
int go16() { int *p16 = 0; printf("%d %d %d %d %d %d %d\n", P16<int*>::value, Q16<double>::value, R16<int*>::value, S16<int*>::value, U16<int*>::value, U16<int>::value, pf16(p16)); return 0; }
template <class T17, class = void> struct P17 : std::false_type {}; template <class T17> struct P17<T17, std::void_t<decltype(std::declval<T17>() + std::declval<T17>())>> : std::true_type {};
int go17() { return P17<int*>::value * 2 + P17<int>::value - 1; }
template <class T18, class = void> struct P18 : std::false_type {}; template <class T18> struct P18<T18, decltype(void(std::declval<T18>() + std::declval<T18>()))> : std::true_type {};
int go18() { return P18<int*>::value * 2 + P18<int>::value - 1; }
template <class T19, class = void> struct P19 : std::false_type {}; template <class T19> struct P19<T19, std::void_t<decltype(std::declval<T19>() + std::declval<T19>())>> : std::true_type {};
int go19() { return P19<int*>::value * 2 + P19<int>::value - 1; }
template <class F20> auto cu20(F20 f20) { return [f20](auto x20) { return [f20, x20](auto... r20) -> decltype(f20(x20, r20...)) { return f20(x20, r20...); }; }; }
int go20() { auto g20 = cu20([](int a20) { return a20 + 1; })(4); return g20() - 5; }
template <class T21> T21 &&dv21(); template <class F21> auto cu21(F21 f21) { return [f21](auto x21) { return [f21, x21](auto... r21) -> decltype(f21(x21, r21...)) { return f21(x21, r21...); }; }; }
int go21() { auto g21 = cu21([](int a21) { return a21 + 1; })(4); using G21 = decltype(g21); decltype(dv21<G21>()()) k21 = 5; return k21 - 5; }
template <class T22> T22 &&dv22(); template <class T22, class = void> struct inv22 { enum { value = 0 }; }; template <class T22> struct inv22<T22, decltype(void(dv22<T22>()()))> { enum { value = 1 }; };
int go22() { auto f22 = [](int a22) { return a22 + 1; }; int x22 = 4; auto g22 = [f22, x22](auto... r22) -> decltype(f22(x22, r22...)) { return f22(x22, r22...); }; return inv22<decltype(g22)>::value - 1 + inv22<decltype(f22)>::value; }
struct S23 { int v23 = 2; template <class T23> auto g23(T23 t23) -> decltype(v23 + t23) { return v23 + t23; } template <class T23> auto h23(T23 t23) const -> decltype(this->v23 + t23) { return v23 + t23; } auto k23(int a23) -> decltype(v23 * a23) { return v23 * a23; } };
int go23() { double v23 = 1.5; double t23 = 2.5; double a23 = 3.5; S23 s23; return sizeof(s23.g23(1)) - 4 + sizeof(s23.h23(1)) - 4 + sizeof(s23.k23(1)) - 4; }
int go24() { int c24 = 3; auto l24 = [c24](auto a24) -> decltype(c24 + a24) { return c24 + a24; }; { double c24 = 1.5; double a24 = 2.5; return sizeof(l24(1)) - 4 + l24(2) - 5; } return 0; }
int v25 = 3; template <class T25> auto f25(T25 t25) -> decltype(v25 + t25) { return v25 + t25; } int go25() { double v25 = 1.5; double t25 = 1; return sizeof(f25(1)) - 4; }
template <class T26> auto f26(T26 t26) -> decltype(t26 + t26) { return t26 + t26; } template <class T26> int g26(T26 t26) { double u26 = t26; return sizeof(f26(1)) - 4; } int go26() { return g26(1.5); }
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
  printf(" = %d\n", go21());
  printf(" = %d\n", go22());
  printf(" = %d\n", go23());
  printf(" = %d\n", go24());
  printf(" = %d\n", go25());
  printf(" = %d\n", go26());
}
