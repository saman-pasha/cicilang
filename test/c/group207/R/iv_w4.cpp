extern "C" int printf(const char *, ...);
int go1() { const int *p1 = new const int; const int *q1 = new const int(1); const int *r1 = new const int[2]; struct S1 { int v1; }; const S1 *s1 = new const S1; const S1 *t1 = new const S1(); struct D1 { D1() { } int v1; }; const D1 *u1 = new const D1; delete p1; return 0; }
struct A2 { virtual ~A2() final {} }; struct B2 : A2 {}; struct C2 : A2 { ~C2() {} }; struct D2 { virtual ~D2() {} }; struct E2 final : D2 { }; struct F2 : E2 { };
int go2() { B2 b2; return 0; }
struct V3 { virtual void f3() {} virtual int g3() { return 0; } }; struct A3 : virtual V3 { void f3() {} }; struct B3 : virtual V3 { void f3() {} int g3() { return 1; } };
struct C3 : A3, B3 {};
struct D3 : A3, B3 { void f3() {} };
struct E3 : C3 { void f3() {} };
int go3() { C3 c3; D3 d3; return 0; }
struct A4 {}; struct B4 : A4 {}; struct C4 { };
int go4() { B4 *b4[2] = {}; A4 **a4 = b4; C4 **c4 = b4; A4 *d4[2]; A4 **e4 = d4; const A4 **f4 = d4; A4 *const *g4 = d4; const A4 *const *h4 = d4; B4 arr4[2]; A4 *i4 = arr4; A4 (*j4)[2] = &arr4; return 0; }
int go5() { char c5 = __builtin_bit_cast(char, 1); int i5 = __builtin_bit_cast(int, 1.5f); struct S5 { S5(const S5 &); int v5; }; S5 *p5 = 0; int k5 = __builtin_bit_cast(int, *p5); int m5[1]; int n5 = __builtin_bit_cast(int, m5); return 0; }
struct A6 {}; struct B6 : A6 {}; struct C6 { };
int go6() { B6 **b6 = 0; A6 **a6 = b6; return 0; }
struct A7 {}; struct B7 : A7 {}; struct C7 { };
int go7() { B7 *b7[2] = {}; C7 **c7 = b7; return 0; }
struct A8 {}; struct B8 : A8 {}; struct C8 { };
int go8() { int *b8[2] = {}; long **c8 = b8; int (*d8)[3] = 0; int (*e8)[2] = d8; return 0; }
struct A9 {}; struct B9 : A9 {}; void f9(A9 **); void g9(const A9 **); void h9(const A9 *const *);
int go9() { B9 *b9[2] = {}; f9(b9); A9 *a9[2] = {}; g9(a9); h9(a9); f9(a9); return 0; }
struct A10 {}; struct B10 : A10 {};
struct S10 { A10 **p10; S10(B10 **b10) : p10(b10) { } }; A10 **r10(B10 **b10) { return b10; } void as10(B10 **b10) { A10 **a10; a10 = b10; }
template <class T10> void t10(T10 **p10, T10 *q10); void u10(B10 **b10, A10 *a10) { t10(b10, a10); }
int go11() { const int *p11 = new const int; const int *q11 = new const int(1); const int *r11 = new const int[2]; struct S11 { int v11; }; const S11 *s11 = new const S11; const S11 *t11 = new const S11(); struct D11 { D11() { } int v11; }; const D11 *u11 = new const D11; delete p11; return 0; }
struct A12 {}; struct B12 : A12 {}; struct C12 { };
int go12() { B12 *b12[2] = {}; A12 **a12 = b12; C12 **c12 = b12; A12 *d12[2]; A12 **e12 = d12; const A12 **f12 = d12; A12 *const *g12 = d12; const A12 *const *h12 = d12; B12 arr12[2]; A12 *i12 = arr12; A12 (*j12)[2] = &arr12; return 0; }
struct A13 { virtual ~A13() final {} }; struct B13 : A13 {}; struct C13 : A13 { ~C13() {} }; struct D13 { virtual ~D13() {} }; struct E13 final : D13 { }; struct F13 : E13 { };
int go13() { B13 b13; return 0; }
struct V14 { virtual void f14() {} virtual int g14() { return 0; } }; struct A14 : virtual V14 { void f14() {} }; struct B14 : virtual V14 { void f14() {} int g14() { return 1; } };
struct C14 : A14, B14 {};
struct D14 : A14, B14 { void f14() {} };
struct E14 : C14 { void f14() {} };
int go14() { C14 c14; D14 d14; return 0; }
int go15() { char c15 = __builtin_bit_cast(char, 1); int i15 = __builtin_bit_cast(int, 1.5f); struct S15 { S15(const S15 &); int v15; }; S15 *p15 = 0; int k15 = __builtin_bit_cast(int, *p15); int m15[1]; int n15 = __builtin_bit_cast(int, m15); return 0; }
int main() { return 0; }
