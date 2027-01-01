#include <type_traits>
extern "C" int printf(const char *, ...);
struct D1 { D1(const D1 &); D1 &operator=(const D1 &); ~D1(); }; union U1 { D1 d1; int i1; }; struct X1 { U1 u1; }; union V1 { D1 d1; int i1; V1() {} ~V1() {} V1(const V1 &) {} };
template <class T1> constexpr int m1 = std::is_trivially_destructible_v<T1> + 2 * std::is_copy_constructible_v<T1> + 4 * std::is_copy_assignable_v<T1> + 8 * std::is_destructible_v<T1> + 16 * std::is_default_constructible_v<T1> + 32 * std::is_move_constructible_v<T1> + 64 * std::is_move_assignable_v<T1> + 128 * std::is_trivially_copyable_v<T1>;
int go1() { return m1<U1>; }
struct D2 { D2(const D2 &); D2 &operator=(const D2 &); ~D2(); }; union U2 { D2 d2; int i2; }; struct X2 { U2 u2; }; union V2 { D2 d2; int i2; V2() {} ~V2() {} V2(const V2 &) {} };
template <class T2> constexpr int m2 = std::is_trivially_destructible_v<T2> + 2 * std::is_copy_constructible_v<T2> + 4 * std::is_copy_assignable_v<T2> + 8 * std::is_destructible_v<T2> + 16 * std::is_default_constructible_v<T2> + 32 * std::is_move_constructible_v<T2> + 64 * std::is_move_assignable_v<T2> + 128 * std::is_trivially_copyable_v<T2>;
int go2() { return m2<X2>; }
struct D3 { D3(const D3 &); D3 &operator=(const D3 &); ~D3(); }; union U3 { D3 d3; int i3; }; struct X3 { U3 u3; }; union V3 { D3 d3; int i3; V3() {} ~V3() {} V3(const V3 &) {} };
template <class T3> constexpr int m3 = std::is_trivially_destructible_v<T3> + 2 * std::is_copy_constructible_v<T3> + 4 * std::is_copy_assignable_v<T3> + 8 * std::is_destructible_v<T3> + 16 * std::is_default_constructible_v<T3> + 32 * std::is_move_constructible_v<T3> + 64 * std::is_move_assignable_v<T3> + 128 * std::is_trivially_copyable_v<T3>;
int go3() { return m3<V3>; }
struct D4 { D4(); D4(const D4 &) = default; D4 &operator=(const D4 &); }; union U4 { D4 d4; int i4; }; struct E4 { ~E4(); }; union W4 { E4 e4; int i4; };
template <class T4> constexpr int m4 = std::is_trivially_destructible_v<T4> + 2 * std::is_copy_constructible_v<T4> + 4 * std::is_copy_assignable_v<T4> + 8 * std::is_destructible_v<T4> + 16 * std::is_default_constructible_v<T4> + 32 * std::is_move_constructible_v<T4> + 64 * std::is_move_assignable_v<T4> + 128 * std::is_trivially_copyable_v<T4>;
int go4() { return m4<U4>; }
struct D5 { D5(); D5(const D5 &) = default; D5 &operator=(const D5 &); }; union U5 { D5 d5; int i5; }; struct E5 { ~E5(); }; union W5 { E5 e5; int i5; };
template <class T5> constexpr int m5 = std::is_trivially_destructible_v<T5> + 2 * std::is_copy_constructible_v<T5> + 4 * std::is_copy_assignable_v<T5> + 8 * std::is_destructible_v<T5> + 16 * std::is_default_constructible_v<T5> + 32 * std::is_move_constructible_v<T5> + 64 * std::is_move_assignable_v<T5> + 128 * std::is_trivially_copyable_v<T5>;
int go5() { return m5<W5>; }
template<class T6> struct O6 { T6 t6; ~O6() requires std::is_trivially_destructible_v<T6> = default; ~O6() {} };
int go6() { return std::is_trivially_destructible_v<O6<int>>; }
int n7; struct Z7 { ~Z7() { n7 += 100; } };
template<class T7> struct O7 { T7 t7; ~O7() requires (sizeof(T7) == 4) { n7 += 1; } ~O7() requires (sizeof(T7) == 8) { n7 += 10; } ~O7() { n7 += 5; } };
int go7() { { O7<int> a7; O7<long> b7; O7<char> c7; O7<Z7> d7; } return n7; }
template <class T8> concept I8 = sizeof(T8) >= 4; template <class T8> concept J8 = I8<T8> && sizeof(T8) >= 8; int n8;
template<class T8> struct O8 { T8 t8; ~O8() { n8 += 1; } ~O8() requires I8<T8> { n8 += 10; } ~O8() requires J8<T8> { n8 += 100; } };
int go8() { { O8<int> a8; O8<long> b8; O8<char> c8; } return n8; }
template<class T9> struct O9 { T9 t9; O9(const O9 &) requires std::is_copy_constructible_v<T9> = default; O9(const O9 &) = delete; O9() = default; }; struct N9 { N9() = default; N9(const N9 &) = delete; };
int go9() { return std::is_copy_constructible_v<O9<int>> + 2 * std::is_copy_constructible_v<O9<N9>>; }
struct AA10 { int a10[2]; int k10; };
int go10() { static_assert(std::is_same_v<decltype((AA10{{5, 6}, 1}.k10)), int &&>); static_assert(std::is_same_v<decltype(AA10{{5, 6}, 1}.k10), int>); return 0; }
struct AA11 { int a11[2]; int k11; };
int go11() { static_assert(std::is_same_v<decltype(AA11{{5, 6}, 1}.a11[0]), int &&>); return 0; }
struct AA12 { int a12[2]; int k12; }; AA12 f12();
int go12() { static_assert(std::is_same_v<decltype(f12().a12[0]), int &&>); static_assert(std::is_same_v<decltype((f12().a12)), int (&&)[2]>); return 0; }
struct AA13 { int a13[2]; int k13; };
int go13() { AA13 x13{}; static_assert(std::is_same_v<decltype(static_cast<AA13 &&>(x13).a13[0]), int &&>); static_assert(std::is_same_v<decltype(x13.a13[0]), int &>); return 0; }
struct AA14 { int a14[2]; }; int n14; struct D14 { int k14; ~D14() { n14 += k14; } }; struct B14 { D14 d14[2]; };
int go14() { static_assert(std::is_same_v<decltype((AA14{{5, 6}}.a14[0])), int &&>); { D14 &&r14 = B14{{{3}, {4}}}.d14[1]; n14 += r14.k14 * 10; } return n14; }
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
