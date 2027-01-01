extern "C" int printf(const char *, ...);
int go1() { struct Q1 { int m1 = 2; Q1(int i1) : m1(i1) {} Q1(int i1, int j1) : Q1(i1 + j1) {} } q1(4, 5); return q1.m1; }
template <class T2> int f2(T2 t2) { struct Q2 { T2 m2; Q2(T2 i2) : m2(i2) {} Q2() : Q2(T2(7)) {} int g2() { struct R2 { int z2; R2() : R2(3) {} R2(int k2) : z2(k2) {} } r2; return r2.z2 + m2; } }; Q2 a2, b2(t2); return a2.g2() * 10 + b2.g2(); }
int go2() { return f2(1) + f2('b') - 100; }
struct A3 { int i3; constexpr A3(int x3) : i3(x3) {} }; template<A3 a3> struct F3 { enum { v3 = a3.i3 }; static int g3() { return a3.i3; } }; template <A3 a3> int h3() { return a3.i3; } template <A3 a3> constexpr int w3 = a3.i3;
int go3() { return F3<A3{3}>::v3 + F3<A3(4)>::g3() * 10 + h3<A3{5}>() + w3<A3(6)>; }
struct A4 { int i4; }; template<A4 a4> struct F4 { int g4() { return a4.i4; } }; 
int go4() { constexpr A4 k4{3}; F4<k4> f4; return F4<k4>().g4() * 10 + f4.g4(); }
struct A5 { int i5; constexpr A5(int x5) : i5(x5) {} }; template<A5 a5> struct F5 { static int g5() { return a5.i5; } };
int go5() { return F5<A5{3}>::g5(); }
struct A6 { int i6; constexpr A6(int x6) : i6(x6) {} }; template<A6 a6> struct F6 { static int g6() { return a6.i6; } };
int go6() { return F6<3>::g6(); }
struct A7 { int i7; constexpr A7(int x7) : i7(x7) {} }; template <A7 a7> int h7() { return a7.i7; }
int go7() { return h7<A7{5}>(); }
struct A8 { int i8; constexpr A8(int x8) : i8(x8) {} }; template <A8 a8> constexpr int w8 = a8.i8;
int go8() { return w8<A8(6)>; }
struct A9 { int i9; constexpr A9(int x9) : i9(x9 + 1) {} }; constexpr A9 k9(2); template<A9 a9> struct F9 { static int g9() { return a9.i9; } };
int go9() { return F9<k9>::g9(); }
struct A10 { int i10; }; template<A10 a10> struct F10 { int g10() { return a10.i10; } }; 
int go10() { constexpr A10 k10{3}; F10<k10> f10; return F10<k10>().g10() * 10 + f10.g10(); }
struct A11 { int i11, j11 = 2; constexpr A11(int x11) : i11(x11 + 1) {} }; template<A11 a11> struct F11 { int g11() { return a11.i11 * 10 + a11.j11; } }; template <A11 a11> int h11() { return a11.i11; } template <A11 a11> constexpr int w11 = a11.j11;
int go11() { constexpr A11 k11(3); static constexpr A11 s11(5); const A11 c11(6); return F11<k11>().g11() + h11<k11>() + w11<k11> + h11<s11>() + F11<s11>().g11(); }
struct P12 { int x12, y12; constexpr bool operator==(const P12 &) const = default; }; template <P12 p12> struct Q12 { static constexpr int s12 = p12.x12 + p12.y12; }; template <class T12> int t12(T12 v12) { constexpr P12 q12{sizeof(T12), 1}; return Q12<q12>::s12 + v12; }
int go12() { return t12(1) * 10 + t12('a') - 90; }
struct A13 { int i13, j13 = 2; constexpr A13(int x13) : i13(x13 + 1) {} }; template <A13 a13> int h13() { return a13.i13; }
int go13() { constexpr A13 k13(3); return h13<k13>(); }
struct A14 { int i14, j14 = 2; constexpr A14(int x14) : i14(x14 + 1) {} }; template <A14 a14> int h14() { return a14.i14; }
int go14() { static constexpr A14 k14(3); return h14<k14>(); }
struct A15 { int i15, j15 = 2; constexpr A15(int x15) : i15(x15 + 1) {} }; template <A15 a15> constexpr int w15 = a15.j15;
int go15() { constexpr A15 k15(3); return w15<k15>; }
struct A16 { int i16, j16 = 2; }; template <A16 a16> int h16() { return a16.i16; } template <auto a16> int g16() { return a16.i16; }
int go16() { constexpr A16 k16{3}; return h16<k16>() + g16<k16>(); }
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
}
