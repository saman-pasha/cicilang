#include <tuple>
#include <utility>
extern "C" int printf(const char *, ...);
union UU1 { int i1; float f1; }; constexpr int uswap1() { UU1 u1{.i1 = 3}; u1.f1 = 1.5f; return 1; } static_assert(uswap1() == 1); int go1() { }
union UU2 { int i2; float f2; }; constexpr int uswap2() { UU2 u2{.f2 = 3}; u2.i2 = 1; return u2.i2; } static_assert(uswap2() == 1); int go2() { }
union UU3 { int i3; char f3; }; constexpr int uswap3() { UU3 u3{.i3 = 3}; u3.f3 = 1; return u3.f3; } static_assert(uswap3() == 1); int go3() { }
union UU4 { int i4; struct { int a4, b4; } s4; }; constexpr int uswap4() { UU4 u4{.i4 = 3}; u4.s4.a4 = 1; u4.s4.b4 = 2; return u4.s4.a4 + u4.s4.b4; } static_assert(uswap4() == 3); int go4() { }
union UU5 { int i5; float f5; int *p5; }; constexpr int uswap5() { int q5 = 7; UU5 u5{.i5 = 3}; u5.p5 = &q5; *u5.p5 = 9; u5.f5 = 2.5f; u5.f5 = u5.f5 * 2; u5.i5 = (int)u5.f5; return u5.i5 + q5; } static_assert(uswap5() == 14); int go5() { }
struct T2_6 { int a6; }; template <> struct std::tuple_size<T2_6> : std::integral_constant<std::size_t, 1> { }; template <> struct std::tuple_element<0, T2_6> { using type = int; };
template <std::size_t I6> const int &get(const T2_6 &t6) { return t6.a6; }
int go6() { T2_6 t6{1}; auto [a6] = t6;
  const auto [b6] = t6; auto &[c6] = t6; const auto &[d6] = t6; auto &&[e6] = t6; return a6 + b6; }
struct T3_7 { int a7; const int &get0_7() const { return a7; } template <std::size_t I7> int get() const { return a7; } }; template <> struct std::tuple_size<T3_7> : std::integral_constant<std::size_t, 1> { }; template <> struct std::tuple_element<0, T3_7> { using type = int; };
struct T4_7 { int a7; }; template <> struct std::tuple_size<T4_7> : std::integral_constant<std::size_t, 1> { }; template <> struct std::tuple_element<0, T4_7> { using type = const int; }; template <std::size_t I7> const int &get(const T4_7 &t7) { return t7.a7; }
struct T5_7 { int a7; }; template <> struct std::tuple_size<T5_7> : std::integral_constant<std::size_t, 1> { }; template <> struct std::tuple_element<0, T5_7> { using type = int; }; template <std::size_t I7> int &get(T5_7 &t7) { return t7.a7; } template <std::size_t I7> const int &get(const T5_7 &t7) { return t7.a7; } template <std::size_t I7> int &&get(T5_7 &&t7) { return (int &&)t7.a7; }
int go7() { T3_7 t7{1}; auto [a7] = t7; auto &[b7] = t7; T4_7 u7{2}; auto [c7] = u7; T5_7 v7{3}; auto [d7] = v7; auto &[e7] = v7; const auto [f7] = v7; d7 = 4; e7 = 5; std::pair<int, int> p7{1, 2}; auto [x7, y7] = p7; const auto &[z7, w7] = p7; return a7 + b7 + c7 + d7 + e7 + f7 - 18 + v7.a7 - 1; }
template<class T8> int k8(T8&&){return __is_array(__remove_reference(T8));}
int go8(){ return k8("abc"); }
struct B9; struct A9 { B9 *p9; int f9() { return p9->x9; } }; struct B9 { int x9; };
int go9() {}
struct A10 {}; struct B10 : A10 {}; struct C10 : B10 { C10() : A10() {} };
int go10() {}
namespace n11 { int v11=1; namespace m11 { int v11=2; struct K11 { int v11=3; static int s11; }; int K11::s11=v11; } }
int go11(){ return n11::m11::K11::s11-2; }
struct A12 { int g12(){ return 0; } }; struct B12 : A12 { int f12(){ return A12::Nope12::g12(); } };
int go12(){ return B12().f12(); }
class A13 { public: int p13=0; }; class B13 : A13 { }; class C13 : public B13 { public: int f13(A13 a13){ return a13.p13; } };
int go13(){ return 0; }
int g14(){return 1;} constinit int a14=g14(); int go14(){ return a14; }
struct Q15{ static constexpr int v15=1; }; template<class T15> concept N15=T15::v15;
static_assert(N15<Q15>); int go15(){}
template<const char* S16> struct A16{};
int go16(){ A16<"abc"> a16; }
template<class T17> struct B17{ template<class S17> friend int g17(const S17&) requires (sizeof(S17)>sizeof(T17)); };
int go17(){ B17<int> b17; }
struct Any18{ template<class T18> constexpr operator T18() const; }; struct A0_18{}; struct A2_18{const char* s18; A0_18 z18;};
int go18(){ return requires{ A2_18{Any18{},Any18{}}; }*2+requires{ A2_18{Any18{},Any18{},Any18{}}; }; }
int main() { return 0; }
