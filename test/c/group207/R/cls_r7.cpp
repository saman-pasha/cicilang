extern "C" int printf(const char *, ...);
int n1; struct A1 { ~A1() { n1++; } }; struct R1 { const A1 &e1; int s1; }; A1 f1() { return A1(); } int h1(const R1 &r1) { return r1.s1; }
int go1() { h1({f1(), 3}); return n1; }
int n2; struct A2 { ~A2() { n2++; } }; struct R2 { const A2 &e2; int s2; }; A2 f2() { return A2(); } int h2(const R2 &r2) { return r2.s2; }
int go2() { h2(R2{f2(), 3}); return n2; }
int n3; struct A3 { ~A3() { n3++; } }; struct R3 { const A3 &e3; int s3; }; A3 f3() { return A3(); } int h3(const R3 &r3) { return r3.s3; }
int go3() { { R3 r3{f3(), 3}; n3 += 10; } return n3; }
int n4; struct A4 { ~A4() { n4++; } }; struct R4 { const A4 &e4; int s4; }; A4 f4() { return A4(); } int h4(const R4 &r4) { return r4.s4; }
int go4() { h4({A4(), 3}); return n4; }
int n5; struct A5 { ~A5() { n5++; } }; struct R5 { const A5 &e5; int s5; }; A5 f5() { return A5(); } int h5(R5 r5) { return r5.s5; }
int go5() { h5({f5(), 3}); return n5; }
int n6; struct A6 { ~A6() { n6++; } }; struct R6 { A6 &&e6; int s6; }; A6 f6() { return A6(); } int h6(R6 r6) { return r6.s6; }
int go6() { h6({f6(), 3}); { R6 r6 = {f6(), 2}; n6 += 10; } R6{A6(), 3}; return n6; }
template<class T7> auto g7(T7 *p7) -> decltype(p7->zz7, 1) { return 1; }
int g7(...) { return 2; }
int go7() { int x7 = 0; return g7(&x7); }
template<class T8> auto g8(T8 *p8) -> decltype(p8->zz8) { return 1; }
int g8(...) { return 2; }
int go8() { int x8 = 0; return g8(&x8); }
template<class T9> auto g9(T9 *p9) -> decltype((void)p9->zz9, 1) { return 1; }
int g9(...) { return 2; }
int go9() { int x9 = 0; return g9(&x9); }
template<class T10> auto g10(T10 p10) -> decltype(p10.zz10, 1) { return 1; }
int g10(...) { return 2; }
int go10() { int x10 = 0; return g10(x10); }
template<class T11> auto g11(T11 *p11) -> decltype(p11->zz11(), 1) { return 1; }
int g11(...) { return 2; }
int go11() { int x11 = 0; return g11(&x11); }
template<class T12> auto g12(T12 *p12) -> decltype(p12->zz12, 1) { return 1; }
int g12(...) { return 2; } struct S12 { int a12; }; struct Z12 { int zz12; };
int go12() { S12 x12{0}; Z12 z12{1}; return g12(&x12) * 10 + g12(&z12); }
template<class T13> auto g13(T13 p13) -> decltype(*p13, 1) { return 1; }
int g13(...) { return 2; } struct S13 { int a13; };
int go13() { S13 x13{0}; return g13(&x13) * 10 + g13(3); }
template<class T14> auto g14(T14 p14) -> decltype(p14->a14, p14 + 1, 1) { return 1; }
int g14(...) { return 2; } struct S14 { int a14; };
int go14() { S14 x14{0}; return g14(&x14) * 10 + g14(3); }
struct S15 { int k15; }; template<class C15, class T15> T15 g15(const C15 &a15, T15 C15::*m15) { return a15.*m15; }
int go15() { S15 x15{1}; return g15(x15, &S15::k15); }
struct S16 { int k16; }; template<class C16, class T16> T16 g16(C16 &a16, T16 C16::*m16) { return a16.*m16; }
int go16() { S16 x16{1}; return g16(x16, &S16::k16); }
struct S17 { int k17; }; template<class C17, class T17> T17 g17(T17 C17::*m17, const C17 &a17) { return a17.*m17; }
int go17() { S17 x17{1}; return g17(&S17::k17, x17); }
struct S18 { int k18; int f18(int i18) const { return k18 + i18; } }; template<class C18, class R18, class... A18> R18 g18(const C18 &a18, R18 (C18::*m18)(A18...) const, A18... as18) { return (a18.*m18)(as18...); }
int go18() { S18 x18{1}; return g18(x18, &S18::f18, 4); }
struct S19 { int k19; long l19 = 4; }; template<class T19> T19 g19(const S19 &a19, T19 S19::*m19) { return a19.*m19; } template<class C19> int h19(int C19::*m19) { return sizeof(C19); }
int go19() { S19 x19{1}; int S19::*p19 = &S19::k19; return g19(x19, &S19::l19) + g19(x19, p19) + h19(p19) + h19(&S19::k19); }
struct S20 { int k20; }; struct D20 : S20 {}; template<class C20, class T20> T20 g20(const C20 *a20, T20 C20::*m20) { return a20->*m20; } template <class C20, class T20, class U20> T20 h20(U20 &&a20, T20 C20::*m20) { return a20.*m20; }
int go20() { S20 x20{1}; D20 d20{{5}}; const S20 y20{8}; return g20(&x20, &S20::k20) + h20(d20, &S20::k20) + h20(y20, &S20::k20); }
struct B0_21 { int v21; B0_21(int x21) : v21(x21) {} B0_21(const B0_21 &o21) : v21(o21.v21) {} }; struct B1_21 : virtual B0_21 { B1_21() : B0_21(1) {} };
struct M21 : B1_21 { M21() : B0_21(9) {} M21(const M21 &o21) = default; };
int go21() { M21 m21; M21 n21(m21); return n21.v21; }
struct B0_22 { int v22; B0_22(int x22) : v22(x22) {} B0_22(const B0_22 &o22) : v22(o22.v22) {} }; struct B1_22 : virtual B0_22 { B1_22() : B0_22(1) {} };
struct M22 : B1_22 { M22() : B0_22(9) {} };
int go22() { M22 m22; M22 n22(m22); return n22.v22; }
struct B0_23 { int v23; B0_23(int x23) : v23(x23) {} B0_23(const B0_23 &o23) : v23(o23.v23) {} }; struct B1_23 : virtual B0_23 { B1_23() : B0_23(1) {} int k23 = 4; };
struct M23 : B1_23 { M23() : B0_23(9) {} M23(const M23 &o23) = default; M23 &operator=(const M23 &) = default; }; struct Z23 : M23, virtual B0_23 { Z23() : B0_23(3) {} int q23 = 5; };
int go23() { M23 m23; M23 n23(m23); m23.v23 = 6; n23 = m23; Z23 z23; z23.k23 = 8; Z23 y23(z23); Z23 w23; w23 = y23; return n23.v23 * 100 + y23.v23 * 10 + y23.k23 + w23.q23 + w23.k23; }
struct V24 { int n24 = 0; }; struct D24 : virtual V24 { int l24 = 2; D24 &operator=(const D24 &o24) { l24 = o24.l24; return *this; } };
struct E24 : D24 { using D24::operator=; };
int go24() { E24 e24; D24 a24; a24.l24 = 8; e24 = a24; return e24.l24; }
struct V25 { int n25 = 0; }; struct D25 : virtual V25 { int l25 = 2; D25 &operator=(const D25 &o25) { l25 = o25.l25; return *this; } };
struct E25 : D25 { };
int go25() { E25 e25; D25 a25; a25.l25 = 8; e25.D25::operator=(a25); return e25.l25; }
struct V26 { int n26 = 0; }; struct D26 : virtual V26 { int l26 = 2; D26 &operator=(const D26 &o26) { l26 = o26.l26; return *this; } D26 &set26(int k26) { l26 = k26; return *this; } };
struct E26 : D26 { };
int go26() { E26 e26; D26 a26; a26.l26 = 8; D26 &r26 = e26; r26 = a26; e26.set26(e26.l26 + 1); E26 f26; f26.set26(4); f26 = e26; return e26.l26 + f26.l26; }
struct V27 { int n27 = 0; }; struct D27 : virtual V27 { int l27 = 2; D27 &operator=(const D27 &o27) { l27 = o27.l27; return *this; } D27 &operator=(int k27) { l27 = k27; n27 = k27; return *this; } };
struct E27 : D27 { using D27::operator=; int q27 = 1; };
int go27() { E27 e27; D27 a27; a27.l27 = 8; e27 = 5; E27 g27; g27 = a27; g27 = g27; return e27.l27 * 10 + e27.n27 + g27.l27 + (e27 = 6).l27; }
struct D28 { int l28 = 2; D28 &operator=(const D28 &o28) { l28 = o28.l28; return *this; } }; struct F28 { int z28; };
struct E28 : F28, D28 { using D28::operator=; };
int go28() { E28 e28; D28 a28; a28.l28 = 8; e28 = a28; return e28.l28; }
struct AA29 { int a29[2]; };
int go29() { int &&s29 = AA29{{5, 6}}.a29[0]; return s29; }
struct AA30 { int a30[2]; }; AA30 f30() { return {{7, 8}}; } int g30(int &&) { return 1; } int g30(const int &) { return 2; }
int go30() { AA30 x30{{1, 2}}; return g30(f30().a30[1]) + g30(x30.a30[0]) * 10 + g30(static_cast<AA30 &&>(x30).a30[1]) * 100 + g30(AA30{{1, 2}}.a30[1]); }
struct AA31 { int a31[2]; }; AA31 f31() { return {{7, 8}}; }
int go31() { int &&r31 = f31().a31[1]; const int &c31 = f31().a31[0]; auto &&q31 = AA31{{4, 5}}.a31[1]; r31++; return r31 + c31 + q31; }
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
  printf(" = %d\n", go27());
  printf(" = %d\n", go28());
  printf(" = %d\n", go29());
  printf(" = %d\n", go30());
  printf(" = %d\n", go31());
}
