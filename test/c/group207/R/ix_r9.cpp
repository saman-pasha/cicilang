#include <utility>
extern "C" int printf(const char *, ...);
namespace s0_1 { struct A1 { int v1; explicit A1(int x1) : v1(x1) { } A1() : v1(0) { } }; struct B1 : A1 { using A1::A1; B1() { } }; }
namespace s1_1 { struct A1 { int v1; explicit A1(int x1) : v1(x1 + 1) { } A1() : v1(0) { } }; struct B1 : A1 { using A1::A1; B1() { } }; }
int go1() { s0_1::B1 a1(3); s1_1::B1 b1(3); printf("%d %d\n", a1.v1, b1.v1); return 0; }
namespace s0_2 { struct A2 { int v2; A2(int x2) : v2(x2) { } }; struct B2 : A2 { using A2::A2; }; }
namespace s1_2 { struct A2 { int v2; A2(int x2) : v2(x2 + 1) { } }; struct B2 : A2 { using A2::A2; }; }
int go2() { s0_2::B2 a2(3); s1_2::B2 b2(3); printf("%d %d\n", a2.v2, b2.v2); return 0; }
struct A3 { int v3; A3(int x3) : v3(x3) { } }; struct B3 : A3 { using A3::A3; };
namespace s1_3 { struct A3 { int v3; A3(int x3) : v3(x3 + 1) { } }; struct B3 : A3 { using A3::A3; }; }
int go3() { B3 a3(3); s1_3::B3 b3(3); printf("%d %d\n", a3.v3, b3.v3); return 0; }
namespace s0_4 { struct A4 { int v4; A4(int x4) : v4(x4) { } }; }
namespace s1_4 { struct A4; struct A4 { int v4; A4(int x4) : v4(x4 + 1) { } }; struct B4 : A4 { using A4::A4; int g4() { return v4; } }; }
int go4() { s0_4::A4 a4(3); s1_4::B4 b4(3); printf("%d %d\n", a4.v4, b4.g4()); return 0; }
namespace s0_5 { struct A5 { int v5; A5(int x5) : v5(x5) { } int f5() { return 1; } }; struct B5 : A5 { using A5::A5; using A5::f5; int f5(int) { return 2; } }; }
namespace s1_5 { struct A5 { int v5; A5(int x5) : v5(x5 + 1) { } int f5() { return 3; } }; struct B5 : A5 { using A5::A5; using A5::f5; int f5(int) { return 4; } }; }
int go5() { s0_5::B5 a5(3); s1_5::B5 b5(3); printf("%d %d %d %d %d %d\n", a5.v5, b5.v5, a5.f5(), a5.f5(1), b5.f5(), b5.f5(1)); return 0; }
struct It6 { int *p6; It6(int *p6) : p6(p6) {} }; struct P6 { int a6; char b6; }; struct CIt6 { int *p6; CIt6(It6 i6) : p6(i6.p6) {} };
struct M6 { template <class I6> int insert6(I6 f6, I6 l6) { return 1; } int insert6(It6 p6, const P6 &v6) { return 2; } int insert6(It6 p6, P6 &&v6) { return 3; } };
int go6() { M6 m6; int x6 = 0; printf("%d\n", m6.insert6(It6(&x6), {7, 'c'})); return 0; }
struct P7 { int a7; char b7; };
int f7(const P7 &v7) { return 2; } int f7(P7 &&v7) { return 3; }
int go7() { printf("%d\n", f7({7, 'c'})); return 0; }
struct P8 { int a8; char b8; };
struct M8 { int f8(int, const P8 &v8) { return 2; } int f8(int, P8 &&v8) { return 3; } };
int go8() { M8 m8; printf("%d\n", m8.f8(1, {7, 'c'})); return 0; }
struct It9 { int *p9; It9(int *p9) : p9(p9) {} }; struct P9 { int a9; char b9; };
struct M9 { int insert9(It9 p9, const P9 &v9) { return 2; } int insert9(It9 p9, P9 &&v9) { return 3; } };
int go9() { M9 m9; int x9 = 0; printf("%d\n", m9.insert9(It9(&x9), {7, 'c'})); return 0; }
template <class I10> int ins10(I10 f10, I10 l10) { return 1; } struct P10 { int a10; char b10; }; struct Q10 { int *p10; }; template <class T10> int ins10(Q10 q10, const T10 &t10, int z10 = 1) { return 2; } int ins10(const Q10 &, const P10 &v10) { return 3; }
int go10() { Q10 q10{ nullptr }; printf("%d %d\n", ins10(q10, {7, 'c'}), ins10(q10, {nullptr})); return 0; }
namespace n1_11 { struct P11 { int a11; char b11; }; struct M11 { int f11(int, const P11 &v11) { return 2; } int f11(int, P11 &&v11) { return 3; } }; }
namespace n2_11 { struct P11 { int a11; char b11; }; struct M11 { int f11(int, const P11 &v11) { return 2; } int f11(int, P11 &&v11) { return 3; } }; }
int go11() { n2_11::M11 m11; printf("%d\n", m11.f11(1, {7, 'c'})); return 0; }
struct X12 { int v12; explicit X12(int i12) : v12(i12) { } }; struct Y12 { int v12; Y12(int i12) : v12(i12) { } };
struct A12 { int a12; X12 x12; }; struct B12 { int a12; Y12 y12; }; struct C12 { const char *s12; int n12; }; struct D12 { int n12; const char *s12; };
int f12(A12) { return 1; } int f12(B12) { return 2; }
int g12(C12) { return 1; } int g12(D12) { return 2; }
int go12() { printf("%d %d %d\n", f12({1, 2}), g12({"a", 1}), g12({1, "a"})); return 0; }
enum class E13 { a13 }; enum F13 { b13 }; struct A13 { E13 e13; int i13; }; struct B13 { F13 f13; int i13; }; struct C13 { int *p13; int i13; }; struct D13 { double d13; int i13; };
int f13(A13) { return 1; } int f13(B13) { return 2; } int f13(C13) { return 3; }
int go13() { int i13 = 3; printf("%d %d %d\n", f13({E13::a13, 1}), f13({b13, 1}), f13({&i13, 1})); return 0; }
struct In14 { int a14; int b14; }; struct A14 { In14 i14; int c14; }; struct B14 { In14 i14; const char *s14; };
int f14(A14) { return 1; } int f14(B14) { return 2; }
int go14() { In14 in14{1, 2}; printf("%d %d %d %d\n", f14({{1, 2}, 3}), f14({{1, 2}, "x"}), f14({in14, 3}), f14({in14, "x"})); return 0; }
namespace n0_15 { struct P15 { int a15; }; int f15(P15) { return 7; } int f15(int) { return 8; } int h15(); struct A15 { int g15(); int k15() { return f15(1); } }; }
namespace n1_15 { struct P15 { operator unsigned() const { return {}; } }; int f15(P15) { return 1; } int f15(P15 &&) { return 2; } template <class X15> int f15(X15 &) { return 3; } int h15(); struct A15 { int g15(); }; }
int n0_15::h15() { return f15(1) * 10 + f15(P15{1}); } int n1_15::h15() { P15 p15; return f15(std::as_const(p15)); }
int n0_15::A15::g15() { P15 p15{2}; return f15(p15) + f15(2); } int n1_15::A15::g15() { P15 p15; return f15(p15); }
int go15() { n0_15::P15 a15{1}; n1_15::P15 b15; const n1_15::P15 c15; n0_15::A15 x15; n1_15::A15 y15; printf("%d %d %d %d %d %d %d %d\n", f15(a15), f15(c15), f15(b15), n0_15::h15(), n1_15::h15(), x15.g15(), y15.g15(), x15.k15()); return 0; }
namespace a16 { struct S16 { }; int f16(S16) { return 1; } int f16(S16, int) { return 2; } }
namespace b16 { struct T16 { }; int f16(T16) { return 3; } int f16(a16::S16, T16) { return 4; } }
int f16(a16::S16, long) { return 5; }
int f16(...) { return 6; }
int go16() { a16::S16 s16; b16::T16 t16; printf("%d %d %d %d %d\n", f16(s16), f16(t16), f16(s16, t16), f16(s16, 1), f16(s16, 1L)); return 0; }
namespace a17 { struct S17 { }; int f17(S17) { return 1; } namespace in17 { struct U17 : S17 { }; int f17(U17 &) { return 2; } int g17() { U17 u17; return f17(u17) * 10 + f17(U17()); } } }
namespace b17 { struct T17 { }; int f17(T17) { return 3; } int g17() { a17::in17::U17 u17; return f17(u17); } }
int go17() { a17::in17::U17 u17; const a17::in17::U17 cu17; printf("%d %d %d %d\n", f17(u17), f17(cu17), a17::in17::g17(), b17::g17()); return 0; }
namespace a18 { struct S18 { friend int f18(S18, S18) { return 9; } friend int g18(const S18 &) { return 8; } }; int f18(S18) { return 1; } }
namespace b18 { struct T18 { operator a18::S18() const { return {}; } }; int f18(T18) { return 3; } int g18(T18) { return 4; } }
int go18() { a18::S18 s18; b18::T18 t18; printf("%d %d %d %d %d\n", f18(s18, s18), f18(s18), g18(s18), f18(t18), g18(t18)); return 0; }
namespace a19 { struct S19 { }; int f19(S19, int) { return 1; } }
namespace b19 { struct T19 { }; int f19(T19, int) { return 2; } int h19(a19::S19 s19) { using a19::f19; return f19(s19, 1); } int k19(a19::S19 s19) { return f19(s19, 1); } }
namespace c19 { using a19::f19; using b19::f19; int z19(a19::S19 s19, b19::T19 t19) { return f19(s19, 1) * 10 + f19(t19, 1); } }
int go19() { a19::S19 s19; b19::T19 t19; using namespace b19; printf("%d %d %d %d %d\n", b19::h19(s19), b19::k19(s19), c19::z19(s19, t19), f19(t19, 1), c19::f19(s19, 2)); return 0; }
struct P20 { int v20 = 1; P20() { } P20(double) { } P20(char, const char *) { } }; struct Q20 : P20 { int d20 = 0; }; struct T20 : Q20 { int e20 = 0; };
int f20(P20 p20) { return p20.v20; }
int go20() { const T20 ct20; T20 t20; const Q20 cq20; printf("%d %d %d\n", f20(ct20), f20(t20), f20(cq20)); P20 p20 = ct20; P20 q20(ct20); P20 r20{ct20}; p20 = ct20; printf("%d\n", p20.v20 + q20.v20 + r20.v20); return 0; }
struct P21 { int v21 = 1; P21() { } P21(bool) { } }; int f21(P21 &p21) { p21.v21++; return 2; } int g21(const P21 &p21) { return p21.v21; } int h21(P21 &&p21) { return p21.v21; }
int go21() { P21 p21; const P21 cp21; printf("%d %d ", f21({p21}), p21.v21); printf("%d %d %d\n", g21({p21}), g21({cp21}), h21({P21()})); P21 &r21 = {p21}; r21.v21 = 9; const P21 &s21{p21}; printf("%d %d\n", p21.v21, s21.v21); return 0; }
struct P22 { int v22 = 1; P22() { } P22(const P22 &p22) : v22(p22.v22 + 100) { } P22(bool) { } }; int g22(const P22 &p22) { return p22.v22; } struct R22 { const P22 &r22; }; struct S22 { const P22 &r22; S22(const P22 &p22) : r22{p22} { } };
int go22() { P22 p22; printf("%d ", g22({p22})); R22 x22{p22}, y22{{p22}}; S22 z22(p22); p22.v22 = 5; printf("%d %d %d\n", x22.r22.v22, y22.r22.v22, z22.r22.v22); int i22 = 3; int &j22 = {i22}; int &k22{i22}; j22++; k22++; const int &l22{i22}; printf("%d %d\n", i22, l22); return 0; }
struct P23 { P23() { } P23(double) { } P23(char, const char *) { } }; struct Q23 : P23 { int d23 = 0; }; struct T23 : Q23 { int d23 = 0; };
int f23(T23 *) { return 1; } int f23(T23 &&) { return 2; } int f23(P23) { return 3; }
int go23() { const T23 ct23; T23 t23; printf("%d %d\n", f23(ct23), f23(t23)); return 0; }
struct P24 { P24() { } P24(double) { } }; struct Q24 : P24 { int d24 = 0; }; struct T24 : Q24 { int d24 = 0; };
int f24(P24) { return 3; }
int go24() { const T24 ct24; T24 t24; printf("%d %d\n", f24(ct24), f24(t24)); return 0; }
struct P25 { P25() { } }; struct Q25 : P25 { int d25 = 0; }; struct T25 : Q25 { int d25 = 0; };
int f25(P25) { return 3; }
int go25() { const T25 ct25; T25 t25; printf("%d %d\n", f25(ct25), f25(t25)); return 0; }
struct P26 { P26() { } }; struct Q26 : P26 { int d26 = 0; }; struct T26 : P26 { int d26 = 0; };
int f26(P26) { return 3; }
int go26() { const T26 ct26; T26 t26; P26 p26 = ct26; P26 q26(ct26); P26 r26{ct26}; p26 = ct26; printf("%d %d\n", f26(ct26), f26(t26)); return 0; }
struct P27 { P27() { } }; struct Q27 : P27 { int d27 = 0; }; struct T27 : Q27 { int d27 = 0; };
int go27() { const T27 ct27; T27 t27; P27 p27 = ct27; P27 q27(ct27); P27 r27{ct27}; p27 = ct27; P27 w27[1] = {ct27}; struct H27 { P27 p27; } h27{ct27}; printf("ok\n"); return 0; }
struct P28 { P28() { } }; struct Q28 : P28 { int d28 = 0; }; struct R28 { int k28 = 5; }; struct T28 : R28, Q28 { int d28 = 0; }; struct V28 : T28 { int z28 = 1; };
P28 g28(const T28 &t28) { return t28; } struct M28 { P28 p28; int i28; M28(const V28 &v28) : p28(v28), i28(v28.k28) { } }; int h28(P28, int a28 = 1) { return a28; } struct Z28 { int m28(P28) const { return 4; } Z28() { } Z28(P28, int) : q28(6) { } int q28 = 0; };
int go28() { V28 v28; const V28 cv28; g28(v28); M28 m28(v28); Z28 z28(cv28, 1); auto l28 = [](P28) { return 9; }; printf("%d %d %d %d %d %d\n", h28(v28), h28(cv28, 3), z28.m28(cv28), z28.q28, m28.i28, l28(cv28)); return 0; }
struct P29 { int v29 = 1; P29() { } P29(const P29 &p29) : v29(p29.v29 + 100) { } P29(bool) { } }; struct R29 { const P29 &r29; }; int go29() { P29 p29; R29 x29{p29}; return 0; }
struct P30 { int v30 = 1; P30() { } P30(const P30 &p30) : v30(p30.v30 + 100) { } P30(bool) { } }; struct R30 { const P30 &r30; }; int go30() { P30 p30; R30 y30{{p30}}; return 0; }
struct P31 { int v31 = 1; P31() { } P31(const P31 &p31) : v31(p31.v31 + 100) { } P31(bool) { } }; struct S31 { const P31 &r31; S31(const P31 &p31) : r31{p31} { } }; int go31() { P31 p31; S31 z31(p31); return 0; }
struct P32 { int v32 = 1; P32() { } }; struct R32 { P32 &r32; }; int go32() { P32 p32; R32 y32{{p32}}; R32 z32 = {{p32}}; return 0; }
struct P33 { int v33 = 1; }; struct R33 { const P33 &r33; }; int go33() { P33 p33; R33 y33{{p33}}; R33 z33 = {{p33}}; return 0; }
struct R34 { const int &r34; int &k34; }; int go34() { int i34 = 1; R34 y34{{i34}, {i34}}; R34 z34 = {{i34}, i34}; return 0; }
struct P35 { int v35 = 1; }; P35 &f35(P35 &p35) { return {p35}; } const P35 &g35(P35 &p35) { return {p35}; } int go35() { P35 p35; return &f35(p35) - &g35(p35); }
struct P36 { int v36 = 1; }; struct R36 { const P36 &r36; }; P36 p36; R36 y36{{p36}}; R36 z36 = {{p36}}; const P36 &q36{p36}; const P36 &w36 = {p36}; struct S36 { const P36 &r36; int k36 = 2; }; S36 s36{{p36}}; int go36() { static R36 t36{{p36}}; return &y36.r36 != &p36 || &z36.r36 != &p36 || &q36 != &p36 || &w36 != &p36 || &s36.r36 != &p36 || &t36.r36 != &p36; }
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
  printf(" = %d\n", go32());
  printf(" = %d\n", go33());
  printf(" = %d\n", go34());
  printf(" = %d\n", go35());
  printf(" = %d\n", go36());
}
