extern "C" int printf(const char *, ...);
struct P1 { operator double() const { return {}; } }; struct T1 : P1 { int d1 = 0; }; T1 t1{1}; int go1() { }
struct P2 { }; struct T2 : P2 { int d2 = 0; }; T2 t2{1}; int go2() { }
struct P3 { }; struct T3 : P3 { int d3 = 0; }; T3 t3{{}, 1}; int go3() { }
struct P4 { }; struct T4 { P4 p4; int d4 = 0; }; T4 t4{1}; int go4() { }
struct P5 { }; struct T5 : P5 { int d5 = 0; }; int f5(const T5 &) { return 1; } int go5() { return f5({1}); }
struct P6 { operator unsigned() const { return {}; } }; struct Q6 { int a6 = 1; double b6 = 2; }; int go6() { P6 p6; Q6 q6{p6}; return q6.a6; }
struct P7 { operator unsigned() const { return {}; } }; int go7() { P7 p7; int i7{p7}; return i7; }
struct P8 { operator unsigned() const { return {}; } }; int go8() { P8 p8; int i8[2] = {p8, 1}; long l8{p8}; return i8[0]; }
struct P9 { operator double() const { return {}; } }; int f9(int) { return 1; } int go9() { P9 p9; return f9({p9}); }
struct P10 { operator double() const { return {}; } }; struct S10 { S10(int) { } }; int go10() { P10 p10; S10 s10{p10}; }
struct P11 { operator double() const { return {}; } }; struct Q11 { int a11; }; int f11(const Q11 &) { return 1; } int go11() { P11 p11; f11({p11}); }
int f12(int) { return 1; } int go12() { double d12 = 2.5; return f12({d12}); }
int f13(int) { return 1; } struct P13 { operator int() const { return 1; } }; int go13() { P13 p13; return f13({p13}); }
int f14(int) { return 1; } struct P14 { operator double() const { return 1; } }; int go14() { P14 p14; return f14({p14}); }
int f15(int) { return 1; } struct P15 { operator double() const { return 1; } }; int go15() { P15 p15; int i15 = {p15}; int j15{p15}; return f15(1); }
struct P16 { operator double() const { return 1; } }; int g16(const P16 &p16) { return {p16}; } struct S16 { int m16; S16(const P16 &p16) : m16{p16} { } }; struct U16 { int m16 = {P16()}; }; int *h16(const P16 &p16) { return new int{p16}; } int go16() { int i16; i16 = {P16()}; U16 u16; }
struct P17 { int v17 = 1; }; struct H17 { P17 &r17; H17(P17 &p17) : r17{p17} { } }; struct J17 { P17 &r17{*new P17}; }; struct K17 { const P17 &a17[1]; }; int go17() { }
struct P18 { }; struct T18 : P18 { int d18 = 0; }; T18 t18{1}; int go18() { }
struct P19 { }; struct T19 { P19 p19; int d19 = 0; }; T19 t19{1}; int go19() { }
struct P20 { }; struct T20 { P20 p20; int d20; }; T20 t20{1}; T20 u20[2] = {1, 2}; int go20() { }
struct P21 { }; struct T21 : P21 { int d21; }; T21 u21[2] = {1, 2}; int go21() { }
struct P22 { }; struct T22 : P22 { int d22; }; int go22() { T22 t22{1}; T22 u22[2] = {1, 2}; T22 *p22 = new T22{1}; delete p22; }
struct P23 { }; struct T23 { P23 p23; int d23 = 0; }; int go23() { T23 t23{1}; static T23 s23{1}; (void)T23{1}; }
struct P24 { }; P24 a24[2] = {1, {}}; int go24() { P24 b24[2] = {1, {}}; P24 c24 = {1}; P24 d24{1}; }
struct P25 { }; struct T25 : P25 { int d25; }; T25 t25{{}, 1}; T25 u25[2] = {{{}, 1}, {{}, 2}}; P25 p25; T25 v25{p25, 1}; T25 w25{P25(), 1}; int go25() { T25 x25{p25, 2}; return x25.d25 - 2; }
struct E26 { }; struct F26 : E26 { }; struct T26 : F26 { int d26; }; T26 t26{E26{}, 1}; int go26() { T26 u26{1}; T26 v26{F26{}, 1}; }
int main() { return 0; }
