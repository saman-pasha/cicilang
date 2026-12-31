extern "C" int printf(const char *, ...);
template<class T1> int f1(T1 t1){return t1.nope1;} template <class T1> auto g1(T1 t1) -> decltype(t1 + 1) { return t1.nope1; }
int go1(){ return sizeof(f1(1)) + sizeof(g1(2L)) + alignof(decltype(f1(2.5))) + noexcept(f1('a')); }
struct Ex2{int k2; explicit Ex2(int x2):k2(x2){}};
template<class T2> struct O2{ T2 v2{}; O2()=default; O2(int t2):v2(t2){} };
int go2(){ O2<Ex2> e2(5); O2<int> i2; return e2.v2.k2 + i2.v2; }
struct Ex3{int k3; explicit Ex3(int x3):k3(x3){}};
template<class T3> struct O3{ T3 v3 = T3(); O3()=default; O3(int t3):v3(t3){} };
int go3(){ O3<Ex3> e3(5); O3<int> i3; return e3.v3.k3 + i3.v3; }
struct Ex4{int k4; explicit Ex4(int x4):k4(x4){}};
template<class T4> struct O4{ T4 v4; O4()=default; O4(int t4):v4(t4){} }; template <class T4> struct P4 : O4<T4> { P4() = default; P4(int k4) : O4<T4>(k4) { } };
int go4(){ O4<Ex4> e4(5); P4<Ex4> p4(4); return e4.v4.k4 + p4.v4.k4; }
template<class T5> int f5(T5 t5){return t5.nope5;}
int go5(){ return sizeof(f5(1)) + sizeof(f5('a') + 2.0); }
struct S6 { char c6[5]; }; template<class T6> S6 f6(T6 t6){return t6.nope6;} template <class T6> S6 &g6(T6) { return T6::x6; }
int go6(){ return sizeof(f6(1)) + sizeof(f6(1).c6) * 10 + alignof(decltype(f6(2.5))) + sizeof(g6(1)); }
template<class T7> int f7(T7 t7){return t7.nope7;} template <class T7> int g7(T7 t7) noexcept { return t7.nope7; }
int go7(){ return noexcept(f7('a')) + 2 * noexcept(g7(1)); }
template<class T8> struct V8 { T8 t8; int m8() { return t8.nope8; } template <class U8> char q8(U8 u8) { return u8.nope8; } static short s8(T8) { return T8::x8; } };
int go8(){ V8<int> v8{3}; return sizeof(v8.m8()) + sizeof(v8.q8(1)) * 10 + sizeof(V8<int>::s8(2)) * 20 + sizeof(V8<char>().m8()); }
template<class T9> int f9(T9 t9){return t9 + 1;}
int go9(){ return sizeof(f9(1)) + f9(2) + sizeof(f9(1L)); }
template <class A10, class B10> concept same10 = __is_same(A10, B10);
template <class E10> struct Un10 { E10 e10; };
template <class T10, class E10> struct Ex10 { T10 v10; E10 e10; bool h10;
  template <class T2_10, same10<T10> Tp2_10> friend constexpr int operator==(const Ex10<Tp2_10, E10> &x10, const T2_10 &y10) { return 1; }
  template <class E2_10> friend constexpr int operator==(const Ex10 &x10, const Un10<E2_10> &y10) { return 2; }
};
int go10() { Ex10<int, int> a10{1, 2, true}; Un10<int> u10{2}; return (a10 == u10) + 10 * (a10 == 1); }
template <class E11> struct Un11 { E11 e11; };
template <class T11, class E11> struct Ex11 { T11 v11; E11 e11; bool h11;
  template <class T2_11> friend constexpr int operator==(const Ex11 &x11, const T2_11 &y11) { return 1; }
  template <class E2_11> friend constexpr int operator==(const Ex11 &x11, const Un11<E2_11> &y11) { return 2; }
};
int go11() { Ex11<int, int> a11{1, 2, true}; Un11<int> u11{2}; return (a11 == u11) + 10 * (a11 == 1); }
template <class A12, class B12> concept same12 = __is_same(A12, B12);
template <class E12> struct Un12 { E12 e12; };
template <class T12, class E12> struct Ex12 { T12 v12; E12 e12; bool h12; };
template <class T2_12, same12<int> Tp2_12> constexpr int f12(const Ex12<Tp2_12, int> &x12, const T2_12 &y12) { return 1; }
template <class E2_12> constexpr int f12(const Ex12<int, int> &x12, const Un12<E2_12> &y12) { return 2; }
int go12() { Ex12<int, int> a12{1, 2, true}; Un12<int> u12{2}; return f12(a12, u12) + 10 * f12(a12, 1); }
template <class A13, class B13> concept same13 = __is_same(A13, B13);
template <class E13> struct Un13 { E13 e13; };
template <class T13, class E13> struct Ex13 { T13 v13; E13 e13; bool h13;
  template <class T2_13, same13<T13> Tp2_13> friend constexpr int g13(const Ex13<Tp2_13, E13> &x13, const T2_13 &y13) { return 1; }
  template <class E2_13> friend constexpr int g13(const Ex13 &x13, const Un13<E2_13> &y13) { return 2; }
};
int go13() { Ex13<int, int> a13{1, 2, true}; Un13<int> u13{2}; return g13(a13, u13) + 10 * g13(a13, 1); }
template <class A14, class B14> concept same14 = __is_same(A14, B14);
template <class E14> struct Un14 { E14 e14; };
template <class T14, class E14> struct Ex14 { T14 v14; E14 e14; bool h14;
  template <class T3_14, class E3_14> friend constexpr int operator==(const Ex14 &x14, const Ex14<T3_14, E3_14> &y14) { return 3; }
  template <class T2_14, same14<T14> Tp2_14> friend constexpr int operator==(const Ex14<Tp2_14, E14> &x14, const T2_14 &y14) { return 1; }
  template <class E2_14> friend constexpr int operator==(const Ex14 &x14, const Un14<E2_14> &y14) { return 2; }
};
int go14() { Ex14<int, int> a14{1, 2, true}; Un14<int> u14{2}; return (a14 == u14) + 10 * (a14 == 1) + 3 * (a14 == a14) + (a14 != u14); }
template <class E15> struct Un15 { E15 e15; }; template <class T15, class E15> struct Ex15 { T15 v15; E15 e15; bool h15; };
template <class T2_15, class Tp2_15> constexpr int f15(const Ex15<Tp2_15, int> &x15, const T2_15 &y15) { return 1; }
template <class E2_15> constexpr int f15(const Ex15<int, int> &x15, const Un15<E2_15> &y15) { return 2; }
int go15() { Ex15<int, int> a15{1, 2, true}; Un15<int> u15{2}; return f15(a15, u15) + 10 * f15(a15, 1); }
template <class A16, class B16> concept same16 = __is_same(A16, B16); template <class E16> struct Un16 { E16 e16; }; template <class T16, class E16> struct Ex16 { T16 v16; E16 e16; bool h16; };
template <class T2_16, same16<int> Tp2_16> constexpr int f16(const Ex16<Tp2_16, int> &x16, const T2_16 &y16) { return 1; }
template <class E2_16, class X16> constexpr int f16(const Ex16<X16, int> &x16, const Un16<E2_16> &y16) { return 2; }
int go16() { Ex16<int, int> a16{1, 2, true}; Un16<int> u16{2}; return f16(a16, u16) + 10 * f16(a16, 1); }
template <class E17> struct Un17 { E17 e17; }; template <class T17, class E17> struct Ex17 { T17 v17; E17 e17; bool h17; };
template <class T2_17> constexpr int f17(int, const T2_17 &y17) { return 1; }
template <class E2_17> constexpr int f17(E2_17, const Un17<E2_17> &y17) { return 2; }
template <class T2_17> constexpr int g17(int, const T2_17 &y17) { return 1; }
template <class E2_17> constexpr int g17(int, const Un17<E2_17> &y17) { return 2; }
int go17() { Un17<int> u17{2}; return g17(1, u17) + 10 * g17(1, 1); }
template <class T18, class U18> struct Pair18 { T18 t18; U18 u18; }; template <class T18> struct Box18 { T18 t18; };
template <class T18, class U18> int g18(const Pair18<T18, U18> &) { return 1; } template <class T18> int g18(const Pair18<T18, int> &) { return 2; }
template <class T18> int h18(Box18<T18> &) { return 3; } template <class T18> int h18(Box18<T18 *> &) { return 4; } template <class T18> int k18(Box18<T18> &&) { return 5; } template <class T18> int k18(Box18<Box18<T18>> &&) { return 6; }
int go18() { Pair18<int, int> p18{1, 2}; Pair18<int, char> q18{1, 'a'}; Box18<int *> b18{nullptr}; Box18<int> c18{1}; return g18(p18) * 2 + g18(q18) + h18(b18) * 3 + h18(c18) + k18(Box18<int>{1}) + k18(Box18<Box18<int>>{{1}}) * 4; }
struct T19{ int f19(T19&&)const&{return 3;} int f19(const T19&)&&{return 4;} int g19(T19 &&) & { return 5; } int g19(const T19 &) && { return 6; } };
int go19(){ T19 a19; const T19 b19{}; return a19.f19(T19{}) + b19.f19(T19{}) * 2 + T19{}.f19(a19) * 3 + a19.g19(T19{}) * 4 + T19{}.g19(a19) * 5; }
struct X20 { int f20(int) const& { return 1; } int f20(int) && { return 2; } };
int go20(){ X20 x20; int i20 = 1; const X20 c20{}; return x20.f20(i20) + X20{}.f20(i20) * 3 + c20.f20(2) * 9 + X20{}.f20(3) * 27; }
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
