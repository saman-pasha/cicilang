extern "C" int printf(const char *, ...);
struct Big1 { int w1; template<class U1> Big1(U1 &&) : w1(1) {} Big1(const Big1 &) : w1(2) {} Big1() : w1(0) {} };
int go1() { Big1 b1; Big1 c1(b1); const Big1 k1; Big1 d1(k1); Big1 e1 = b1; Big1 f1(static_cast<Big1 &&>(b1)); Big1 g1{b1}; return c1.w1 * 10000 + d1.w1 * 1000 + e1.w1 * 100 + f1.w1 * 10 + g1.w1 == 12111; }
struct S2 { int m2; S2() : m2(2) {} S2(S2 &, int = 0) : m2(7) {} S2(const S2 &) : m2(3) {} };
int go2() { S2 a2; S2 b2(a2); const S2 k2; S2 c2(k2); S2 d2 = a2; S2 e2 = S2(); return b2.m2 * 100 + c2.m2 * 10 + d2.m2 + e2.m2; }
struct W3 { int w3 = 0; W3() {} template <class U3> W3(U3 &&) : w3(1) {} }; struct V3 { int w3 = 0; V3() {} template <class U3> V3(const U3 &) : w3(1) {} }; struct X3 { int w3 = 0; X3() {} template <class U3> X3(U3) : w3(1) {} }; struct Y3 { int w3 = 0; Y3() {} template <class U3> Y3(U3 &) : w3(1) {} };
int go3() { W3 a3; W3 b3(a3); const W3 k3; W3 c3(k3); V3 d3; V3 e3(d3); X3 f3; X3 g3(f3); Y3 h3; Y3 i3(h3); const Y3 j3; Y3 l3(j3); return b3.w3 * 100000 + c3.w3 * 10000 + e3.w3 * 1000 + g3.w3 * 100 + i3.w3 * 10 + l3.w3 == 100010; }
struct E4 { int w4 = 0; E4() {} template <class U4> explicit E4(U4 &&) : w4(1) {} E4(const E4 &) : w4(2) {} }; struct H4 { E4 e4; }; E4 f4(E4 e4) { return e4; }
int go4() { E4 a4; E4 b4 = a4; E4 c4(a4); H4 h4{a4}; H4 k4(h4); H4 m4{c4}; E4 r4 = f4(a4); return b4.w4 * 10000 + c4.w4 * 1000 + h4.e4.w4 * 100 + k4.e4.w4 * 10 + r4.w4; }
struct Q5 { int w5 = 0; Q5() {} Q5(Q5 &) : w5(1) {} Q5(const Q5 &) : w5(2) {} Q5(Q5 &&) : w5(3) {} Q5(const Q5 &&) : w5(4) {} }; struct D5 : Q5 { D5() {} D5(const D5 &d5) : Q5(d5) {} D5(D5 &d5, int) : Q5(d5) {} };
int go5() { Q5 a5; const Q5 k5; Q5 b5(a5), c5(k5), d5(static_cast<Q5 &&>(a5)), e5(static_cast<const Q5 &&>(k5)); D5 x5; D5 y5(x5); D5 z5(x5, 1); return b5.w5 * 1000 + c5.w5 * 100 + d5.w5 * 10 + e5.w5 - 1000 + y5.w5 * 2 + z5.w5 * 3; }
struct Y6 { int w6 = 0; Y6() {} template <class U6> Y6(U6 &) : w6(1) {} };
int go6() { Y6 h6; Y6 i6(h6); return i6.w6; }
struct Y7 { int w7 = 0; Y7() {} template <class U7> Y7(U7 &) : w7(1) {} };
int go7() { const Y7 j7; Y7 l7(j7); return l7.w7; }
struct Y8 { int w8 = 0; Y8() {} template <class U8> Y8(U8 &) : w8(1) {} };
int go8() { Y8 h8; Y8 i8(h8); const Y8 j8; Y8 l8(j8); return i8.w8 * 10 + l8.w8; }
struct E9 { int w9 = 0; E9() {} template <class U9> explicit E9(U9 &&) : w9(1) {} E9(const E9 &) : w9(2) {} };
int go9() { E9 a9; E9 b9 = a9; E9 c9(a9); return b9.w9 * 10 + c9.w9; }
struct E10 { int w10 = 0; E10() {} template <class U10> explicit E10(U10 &&) : w10(1) {} E10(const E10 &) : w10(2) {} }; struct H10 { E10 e10; };
int go10() { E10 a10; H10 h10{a10}; H10 k10(h10); return h10.e10.w10 * 10 + k10.e10.w10; }
struct E11 { int w11 = 0; E11() {} template <class U11> explicit E11(U11 &&) : w11(1) {} E11(const E11 &) : w11(2) {} }; E11 f11(E11 e11) { return e11; }
int go11() { E11 a11; E11 r11 = f11(a11); return r11.w11; }
struct Q12 { int w12 = 0; Q12() {} Q12(Q12 &) : w12(1) {} Q12(const Q12 &) : w12(2) {} }; struct H12 { Q12 q12; int a12[2]; Q12 r12[2]; }; struct K12 : Q12 { Q12 z12; }; struct G12 { Q12 *p12; const char *s12; Q12 &r12; };
int go12() { H12 h12; h12.a12[1] = 5; H12 k12(h12); const H12 c12 = h12; H12 m12 = c12; K12 x12; K12 y12 = x12; Q12 o12; G12 g12{&o12, "a", o12}; G12 g2_12 = g12; return k12.q12.w12 + k12.r12[1].w12 * 3 + m12.q12.w12 * 10 + k12.a12[1] + y12.w12 * 20 + y12.z12.w12 * 30 + (g2_12.s12[0] == 'a') + (&g2_12.r12 == &o12); }
struct Q13 { int w13 = 0; Q13() {} Q13(Q13 &) : w13(1) {} }; struct H13 { Q13 q13; int k13 = 4; };
int go13() { H13 h13; H13 k13(h13); return k13.q13.w13 * 10 + k13.k13; }
struct Q14 { int w14 = 0; Q14 &operator=(Q14 &) { w14 = 1; return *this; } Q14 &operator=(const Q14 &) { w14 = 2; return *this; } }; struct H14 { Q14 q14; int a14[2]; Q14 r14[2]; }; struct K14 : Q14 { Q14 z14; };
int go14() { H14 h14; h14.a14[1] = 5; H14 k14; k14 = h14; const H14 c14 = h14; H14 m14; m14 = c14; K14 x14; K14 y14; y14 = x14; return k14.q14.w14 + k14.r14[1].w14 * 3 + m14.q14.w14 * 10 + k14.a14[1] + y14.w14 * 20 + y14.z14.w14 * 30; }
struct A15 { int n15; A15(int k15 = 0) : n15(k15) {} operator int() const { return n15 + 5; } };
struct B15 : A15 { B15(int k15) : A15(k15) {} };
int go15() { B15 b15(1); A15 x15 = b15; A15 y15(b15); A15 z15(static_cast<B15 &&>(b15)); A15 w15{b15}; return x15.n15 * 1000 + y15.n15 * 100 + z15.n15 * 10 + w15.n15 - 1000; }
struct A16 { int n16; A16(int k16 = 0) : n16(k16) {} A16(const A16 &o16) : n16(o16.n16 + 1) {} operator int() const { return n16 + 5; } };
struct B16 : A16 { B16(int k16) : A16(k16) {} };
int go16() { B16 b16(1); A16 x16 = b16; A16 y16(b16); return x16.n16 * 10 + y16.n16; }
struct A17 { int n17 = 0; A17() {} template <class U17> A17(U17 &&) : n17(7) {} }; struct B17 : A17 { B17() {} }; struct D17 : A17 { D17() {} D17(const D17 &d17) : A17(d17) {} }; struct F17; struct E17 { int n17 = 0; E17() {} E17(int) : n17(3) {} E17(const F17 &) : n17(9) {} }; struct F17 : E17 { operator int() const { return 1; } };
int go17() { B17 b17; A17 x17 = b17; D17 d17; D17 e17(d17); F17 f17; E17 g17 = f17; return x17.n17 * 10 + e17.n17 + g17.n17; }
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
