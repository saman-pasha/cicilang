#include <compare>
extern "C" int printf(const char *, ...);
struct P1 { int a1 = 1; P1() { } P1(const P1 &p1) : a1(p1.a1 + 10) { } P1(P1 &&p1) : a1(p1.a1 + 100) { } P1 &operator=(const P1 &) = default; ~P1() { } virtual int v1() const { return 1; } }; struct D1 : P1 { int b1 = 2; int v1() const override { return 2; } }; struct R1 { D1 d1; operator D1() const { return D1(); } }; struct L1 { D1 d1; operator D1 &() { return d1; } }; struct X1 { D1 d1; operator const D1 &() const { return d1; } operator int() const { return 9; } };
struct Q1 { P1 p1; int n1; }; int f1(P1 p1) { return p1.a1 + p1.v1() * 1000; } int h1(const P1 &p1) { return p1.a1 + p1.v1() * 1000; } int k1(P1 &&p1) { return p1.a1 + p1.v1() * 1000; } int m1(P1 &p1) { p1.a1 = 7; return p1.v1(); }
int go1() { R1 r1; L1 l1; X1 x1; printf("%d %d %d\n", f1(r1), f1(l1), f1(x1)); return 0; }
struct P2 { int a2 = 1; P2() { } P2(const P2 &p2) : a2(p2.a2 + 10) { } P2(P2 &&p2) : a2(p2.a2 + 100) { } P2 &operator=(const P2 &) = default; ~P2() { } virtual int v2() const { return 1; } }; struct D2 : P2 { int b2 = 2; int v2() const override { return 2; } }; struct R2 { D2 d2; operator D2() const { return D2(); } }; struct L2 { D2 d2; operator D2 &() { return d2; } }; struct X2 { D2 d2; operator const D2 &() const { return d2; } operator int() const { return 9; } };
struct Q2 { P2 p2; int n2; }; int f2(P2 p2) { return p2.a2 + p2.v2() * 1000; } int h2(const P2 &p2) { return p2.a2 + p2.v2() * 1000; } int k2(P2 &&p2) { return p2.a2 + p2.v2() * 1000; } int m2(P2 &p2) { p2.a2 = 7; return p2.v2(); }
int go2() { R2 r2; L2 l2; X2 x2; printf("%d %d %d\n", h2(r2), h2(l2), h2(x2)); return 0; }
struct P3 { int a3 = 1; P3() { } P3(const P3 &p3) : a3(p3.a3 + 10) { } P3(P3 &&p3) : a3(p3.a3 + 100) { } P3 &operator=(const P3 &) = default; ~P3() { } virtual int v3() const { return 1; } }; struct D3 : P3 { int b3 = 2; int v3() const override { return 2; } }; struct R3 { D3 d3; operator D3() const { return D3(); } }; struct L3 { D3 d3; operator D3 &() { return d3; } }; struct X3 { D3 d3; operator const D3 &() const { return d3; } operator int() const { return 9; } };
struct Q3 { P3 p3; int n3; }; int f3(P3 p3) { return p3.a3 + p3.v3() * 1000; } int h3(const P3 &p3) { return p3.a3 + p3.v3() * 1000; } int k3(P3 &&p3) { return p3.a3 + p3.v3() * 1000; } int m3(P3 &p3) { p3.a3 = 7; return p3.v3(); }
int go3() { R3 r3; L3 l3; X3 x3; printf("%d %d %d\n", k3(r3), m3(l3), l3.d3.a3); return 0; }
struct P4 { int a4 = 1; P4() { } P4(const P4 &p4) : a4(p4.a4 + 10) { } P4(P4 &&p4) : a4(p4.a4 + 100) { } P4 &operator=(const P4 &) = default; ~P4() { } virtual int v4() const { return 1; } }; struct D4 : P4 { int b4 = 2; int v4() const override { return 2; } }; struct R4 { D4 d4; operator D4() const { return D4(); } }; struct L4 { D4 d4; operator D4 &() { return d4; } }; struct X4 { D4 d4; operator const D4 &() const { return d4; } operator int() const { return 9; } };
struct Q4 { P4 p4; int n4; }; int f4(P4 p4) { return p4.a4 + p4.v4() * 1000; } int h4(const P4 &p4) { return p4.a4 + p4.v4() * 1000; } int k4(P4 &&p4) { return p4.a4 + p4.v4() * 1000; } int m4(P4 &p4) { p4.a4 = 7; return p4.v4(); }
int go4() { R4 r4; L4 l4; X4 x4; P4 a4 = r4, b4(l4), d4 = x4; printf("%d %d %d\n", a4.a4, b4.a4, d4.a4); return 0; }
struct P5 { int a5 = 1; P5() { } P5(const P5 &p5) : a5(p5.a5 + 10) { } P5(P5 &&p5) : a5(p5.a5 + 100) { } P5 &operator=(const P5 &) = default; ~P5() { } virtual int v5() const { return 1; } }; struct D5 : P5 { int b5 = 2; int v5() const override { return 2; } }; struct R5 { D5 d5; operator D5() const { return D5(); } }; struct L5 { D5 d5; operator D5 &() { return d5; } }; struct X5 { D5 d5; operator const D5 &() const { return d5; } operator int() const { return 9; } };
struct Q5 { P5 p5; int n5; }; int f5(P5 p5) { return p5.a5 + p5.v5() * 1000; } int h5(const P5 &p5) { return p5.a5 + p5.v5() * 1000; } int k5(P5 &&p5) { return p5.a5 + p5.v5() * 1000; } int m5(P5 &p5) { p5.a5 = 7; return p5.v5(); }
int go5() { R5 r5; L5 l5; X5 x5; P5 c5{r5}; printf("%d\n", c5.a5); return 0; }
struct P6 { int a6 = 1; P6() { } P6(const P6 &p6) : a6(p6.a6 + 10) { } P6(P6 &&p6) : a6(p6.a6 + 100) { } P6 &operator=(const P6 &) = default; ~P6() { } virtual int v6() const { return 1; } }; struct D6 : P6 { int b6 = 2; int v6() const override { return 2; } }; struct R6 { D6 d6; operator D6() const { return D6(); } }; struct L6 { D6 d6; operator D6 &() { return d6; } }; struct X6 { D6 d6; operator const D6 &() const { return d6; } operator int() const { return 9; } };
struct Q6 { P6 p6; int n6; }; int f6(P6 p6) { return p6.a6 + p6.v6() * 1000; } int h6(const P6 &p6) { return p6.a6 + p6.v6() * 1000; } int k6(P6 &&p6) { return p6.a6 + p6.v6() * 1000; } int m6(P6 &p6) { p6.a6 = 7; return p6.v6(); }
int go6() { R6 r6; L6 l6; X6 x6; Q6 q6{r6, 1}; printf("%d\n", q6.p6.a6); return 0; }
struct P7 { int a7 = 1; P7() { } P7(const P7 &p7) : a7(p7.a7 + 10) { } P7(P7 &&p7) : a7(p7.a7 + 100) { } P7 &operator=(const P7 &) = default; ~P7() { } virtual int v7() const { return 1; } }; struct D7 : P7 { int b7 = 2; int v7() const override { return 2; } }; struct R7 { D7 d7; operator D7() const { return D7(); } }; struct L7 { D7 d7; operator D7 &() { return d7; } }; struct X7 { D7 d7; operator const D7 &() const { return d7; } operator int() const { return 9; } };
struct Q7 { P7 p7; int n7; }; int f7(P7 p7) { return p7.a7 + p7.v7() * 1000; } int h7(const P7 &p7) { return p7.a7 + p7.v7() * 1000; } int k7(P7 &&p7) { return p7.a7 + p7.v7() * 1000; } int m7(P7 &p7) { p7.a7 = 7; return p7.v7(); }
int go7() { R7 r7; L7 l7; X7 x7; P7 *z7 = new P7(r7); printf("%d\n", z7->a7); delete z7; return 0; }
struct P8 { int a8 = 1; P8() { } P8(const P8 &p8) : a8(p8.a8 + 10) { } P8(P8 &&p8) : a8(p8.a8 + 100) { } P8 &operator=(const P8 &) = default; ~P8() { } virtual int v8() const { return 1; } }; struct D8 : P8 { int b8 = 2; int v8() const override { return 2; } }; struct R8 { D8 d8; operator D8() const { return D8(); } }; struct L8 { D8 d8; operator D8 &() { return d8; } }; struct X8 { D8 d8; operator const D8 &() const { return d8; } operator int() const { return 9; } };
struct Q8 { P8 p8; int n8; }; int f8(P8 p8) { return p8.a8 + p8.v8() * 1000; } int h8(const P8 &p8) { return p8.a8 + p8.v8() * 1000; } int k8(P8 &&p8) { return p8.a8 + p8.v8() * 1000; } int m8(P8 &p8) { p8.a8 = 7; return p8.v8(); }
int go8() { R8 r8; L8 l8; X8 x8; P8 a8; a8 = r8; a8 = l8; printf("%d\n", a8.a8); return 0; }
struct P9 { int a9 = 1; P9() { } P9(const P9 &p9) : a9(p9.a9 + 10) { } P9(P9 &&p9) : a9(p9.a9 + 100) { } P9 &operator=(const P9 &) = default; ~P9() { } virtual int v9() const { return 1; } }; struct D9 : P9 { int b9 = 2; int v9() const override { return 2; } }; struct R9 { D9 d9; operator D9() const { return D9(); } }; struct L9 { D9 d9; operator D9 &() { return d9; } }; struct X9 { D9 d9; operator const D9 &() const { return d9; } operator int() const { return 9; } };
struct Q9 { P9 p9; int n9; }; int f9(P9 p9) { return p9.a9 + p9.v9() * 1000; } int h9(const P9 &p9) { return p9.a9 + p9.v9() * 1000; } int k9(P9 &&p9) { return p9.a9 + p9.v9() * 1000; } int m9(P9 &p9) { p9.a9 = 7; return p9.v9(); }
int go9() { R9 r9; L9 l9; X9 x9; const P9 &y9 = r9; printf("%d %d\n", y9.a9, y9.v9()); return 0; }
struct P10 { int a10 = 1; P10() { } P10(const P10 &p10) : a10(p10.a10 + 10) { } P10(P10 &&p10) : a10(p10.a10 + 100) { } P10 &operator=(const P10 &) = default; ~P10() { } virtual int v10() const { return 1; } }; struct D10 : P10 { int b10 = 2; int v10() const override { return 2; } }; struct R10 { D10 d10; operator D10() const { return D10(); } }; struct L10 { D10 d10; operator D10 &() { return d10; } }; struct X10 { D10 d10; operator const D10 &() const { return d10; } operator int() const { return 9; } };
struct Q10 { P10 p10; int n10; }; int f10(P10 p10) { return p10.a10 + p10.v10() * 1000; } int h10(const P10 &p10) { return p10.a10 + p10.v10() * 1000; } int k10(P10 &&p10) { return p10.a10 + p10.v10() * 1000; } int m10(P10 &p10) { p10.a10 = 7; return p10.v10(); }
int go10() { R10 r10; L10 l10; X10 x10; P10 arr10[2] = {r10, l10}; printf("%d %d\n", arr10[0].a10, arr10[1].a10); return 0; }
struct P11 { int a11 = 1; P11() { } P11(const P11 &p11) : a11(p11.a11 + 10) { } P11(P11 &&p11) : a11(p11.a11 + 100) { } P11 &operator=(const P11 &) = default; ~P11() { } virtual int v11() const { return 1; } }; struct D11 : P11 { int b11 = 2; int v11() const override { return 2; } }; struct R11 { D11 d11; operator D11() const { return D11(); } }; struct L11 { D11 d11; operator D11 &() { return d11; } }; struct X11 { D11 d11; operator const D11 &() const { return d11; } operator int() const { return 9; } };
struct Q11 { P11 p11; int n11; }; int f11(P11 p11) { return p11.a11 + p11.v11() * 1000; } int h11(const P11 &p11) { return p11.a11 + p11.v11() * 1000; } int k11(P11 &&p11) { return p11.a11 + p11.v11() * 1000; } int m11(P11 &p11) { p11.a11 = 7; return p11.v11(); }
int go11() { R11 r11; L11 l11; X11 x11; P11 &w11 = l11; w11.a11 = 5; printf("%d\n", l11.d11.a11); return 0; }
struct P12 { int a12 = 1; }; struct D12 : P12 { }; struct R12 { operator D12() const { return D12(); } }; int go12() { R12 r12; P12 t12(r12); return t12.a12 - 1; }
struct P13 { int a13 = 1; }; struct D13 : P13 { int b13 = 2; }; struct R13 { operator D13() const { return D13(); } }; int f13(P13 p13) { return p13.a13; } P13 g13() { return R13(); } int go13() { P13 s13 = R13(); R13 r13; P13 t13(r13); return f13(r13) + g13().a13 + s13.a13 + t13.a13 - 4; }
struct P14 { int a14; P14() : a14(1) { } P14(const P14 &p14) : a14(p14.a14 + 1) { } }; struct D14 : P14 { int b14 = 2; }; struct R14 { operator D14() const { return D14(); } }; int f14(P14 p14) { return p14.a14; } P14 g14() { return R14(); } int go14() { P14 s14 = R14(); R14 r14; P14 t14(r14); return f14(r14) + g14().a14 + s14.a14 + t14.a14 - 8; }
struct P15 { int a15 = 1; }; struct D15 : P15 { int b15 = 2; }; struct R15 { operator D15 &() const { static D15 d15; return d15; } }; int f15(P15 p15) { return p15.a15; } int h15(const P15 &p15) { return p15.a15; } int go15() { P15 s15 = R15(); R15 r15; return f15(r15) + s15.a15 + h15(r15) - 3; }
template <int N16> struct Ret16 { int v16 = N16; }; enum class F16 { f0_16 }; enum E16 { e0_16, e1_16 }; struct A16 { A16() { } explicit A16(int) { } }; struct B16 : A16 { }; 
template <class T16> Ret16<3> operator-(F16, T16) { return {}; } Ret16<6> operator&&(E16, F16) { return {}; } template <class T16> Ret16<9> operator*(const F16 &, T16) { return {}; }
struct C16 { template <class T16> Ret16<1> operator==(const T16 &) { return {}; } template <class T16> Ret16<5> operator!=(T16 &&) { return {}; } }; template <class T16> int f16(const T16 &) { return 1; } template <class T16> int f16(T16 &&) { return 5; }
template <class U16, class W16> int ne16(U16 &&u16, W16 &&w16) { if constexpr (requires { static_cast<U16 &&>(u16) != static_cast<W16 &&>(w16); }) return (static_cast<U16 &&>(u16) != static_cast<W16 &&>(w16)).v16; else return -1; }
int go16() { const A16 ca16; A16 a16; printf("%d %d %d\n", (F16::f0_16 - nullptr).v16, (e0_16 && F16::f0_16).v16, (F16::f0_16 * nullptr).v16); printf("%d %d %d %d %d\n", f16(ca16), f16(a16), ne16(C16{}, ca16), ne16(C16{}, a16), ne16(C16{}, A16())); return 0; }
struct A17 { A17(const char *) { } A17() { } }; struct C17 { operator int() const { return 1; } }; struct X17 { explicit operator bool() const { return true; } }; struct Y17 { operator X17() const { return X17(); } explicit operator int() const { return 1; } };
int operator&&(const A17 &, C17) { return 4; } int operator&&(const X17 &, A17) { return 5; } int operator||(A17, A17) { return 6; } struct M17 { int m17; };
template <class U17, class W17> int an17(U17 &&u17, W17 &&w17) { if constexpr (requires { static_cast<U17 &&>(u17) && static_cast<W17 &&>(w17); }) return static_cast<U17 &&>(u17) && static_cast<W17 &&>(w17); else return -1; }
template <class U17, class W17> int orr17(U17 &&u17, W17 &&w17) { if constexpr (requires { static_cast<U17 &&>(u17) || static_cast<W17 &&>(w17); }) return static_cast<U17 &&>(u17) || static_cast<W17 &&>(w17); else return -1; }
template <class U17> int no17(U17 &&u17) { if constexpr (requires { !static_cast<U17 &&>(u17); }) return !static_cast<U17 &&>(u17); else return -1; }
int go17() { A17 a17; C17 c17; X17 x17; Y17 y17; int M17::*p17 = &M17::m17; const char *s17 = "a"; printf("%d %d %d %d %d %d %d %d ", an17(nullptr, c17), an17(a17, c17), an17(x17, a17), an17(x17, c17), an17(c17, c17), an17(x17, s17), an17(x17, x17), an17(p17, c17)); printf("%d %d %d %d ", orr17(a17, a17), orr17(x17, a17), orr17(nullptr, nullptr), orr17(c17, x17)); printf("%d %d %d %d %d %d\n", no17(x17), no17(c17), no17(y17), no17(a17), no17(nullptr), no17(p17)); return 0; }
typedef decltype(nullptr) N18; template <class U18> int f18(U18 &&u18) { return !u18; } template <class U18> int g18(U18 u18) { return !u18; } template <class U18> int h18(U18 &&u18) { return static_cast<U18 &&>(u18) ? 1 : 0; } template <class U18> bool k18(U18 &&u18) { return bool(u18); }
int go18() { N18 n18 = nullptr; N18 &r18 = n18; const N18 c18 = nullptr; printf("%d %d %d %d %d\n", !n18, !r18, !c18, n18 || n18, r18 || c18); printf("%d %d %d %d %d %d\n", f18(nullptr), f18(n18), g18(nullptr), h18(nullptr), h18(n18), k18(n18)); if (n18) printf("a"); if (r18) printf("b"); if (!r18) printf("c"); printf("%d%d\n", r18 == nullptr, r18 != nullptr); int *p18 = r18; printf("%d\n", p18 == nullptr); struct S18 { N18 m18; } s18{nullptr}; printf("%d %d\n", !s18.m18, s18.m18 ? 1 : 0); return 0; }
struct A19 { bool operator==(const A19 &) { return true; } }; struct C19 { int v19; }; int operator<=>(C19 &a19, const C19 &b19) { return a19.v19 - b19.v19; }
template <class T19> concept Eq19 = requires(T19 a19) { a19 == a19; }; template <class T19> concept Cm19 = requires(T19 a19) { a19 <=> a19; };
template <class T19> int f19(T19 a19) { if constexpr (requires { a19 == a19; }) return 1; else return 0; }
template <class T19> auto g19(T19 a19, int) -> decltype(a19 == a19) { return true; } template <class T19> int g19(T19 a19, long) { return 5; }
template <class T19> int h19(T19 a19) { return a19 == a19; }
int go19() { A19 a19; C19 c19{1}; printf("%d %d %d %d %d\n", Eq19<A19>, Cm19<C19>, f19(a19), (int)g19(a19, 1), h19(a19)); printf("%d\n", requires { a19 == a19; }); return 0; }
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
}
