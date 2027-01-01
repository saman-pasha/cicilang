#include <initializer_list>
extern "C" int printf(const char *, ...);
struct B1 { int n1; B1(int a1, int b1) : n1(0) {} explicit B1(std::initializer_list<int> l1) : n1(l1.size() + 5) {} };
B1 mk1() { return {1, 2}; }
B1 c1 = {5, 6};
int go1() { B1 d1{5, 6}; B1 e1 = {1, 2, 3}; }
struct B2 { int n2; explicit B2(int a2, const char *b2) : n2(0) {} B2(std::initializer_list<int> l2) : n2(l2.size() + 5) {} };
int go2() { B2 e2 = {1, "a"}; B2 f2 = {1, 2}; }
template <class T3> struct Arr3 { T3 t3[1]; }; template <class T3> struct H3 { T3 t3; }; template <class T3> struct Two3 { T3 a3; T3 b3; }; double d3; int i3; char c3; struct A3 { double r3; }; struct B3 { double w3, h3; } b3;
int go3() { (void)Arr3<int>{{d3}}; (void)Arr3<int>{d3}; (void)H3<int>{d3}; (void)H3<int *>{i3}; (void)H3<int>{1, 2}; (void)Two3<int>{1, d3}; }
template <class T4> struct Arr4 { T4 t4[1]; }; template <class T4> struct H4 { T4 t4; }; template <class T4> struct Two4 { T4 a4; T4 b4; }; double d4; int i4; char c4; struct A4 { double r4; }; struct B4 { double w4, h4; } b4;
int go4() { (void)H4<A4>{b4}; }
template <class T5> struct Arr5 { T5 t5[1]; }; template <class T5> struct H5 { T5 t5; }; template <class T5> struct Two5 { T5 a5; T5 b5; }; double d5; int i5; char c5; struct A5 { double r5; }; struct B5 { double w5, h5; } b5;
int go5() { (void)Arr5<A5>{{b5}}; (void)Arr5<A5>{b5}; (void)Two5<A5>{{}, b5}; }
template <class T6> struct H6 { T6 t6; }; int i6; int go6() { (void)H6<int *>{i6}; }
template <class T7> struct Arr7 { T7 t7[1]; }; double d7; int go7() { (void)Arr7<int>{d7}; }
struct H8 { int *t8; }; int i8; int go8() { (void)H8{i8}; }
struct Arr9 { int t9[2]; }; double d9; int go9() { (void)Arr9{1, d9}; Arr9 a9{1, d9}; Arr9 b9 = {1, d9}; }
struct In10 { int t10[2]; }; struct Arr10 { In10 i10; int k10; }; double d10; int go10() { (void)Arr10{1, d10, 3}; Arr10 a10{1, d10, 3}; Arr10 b10 = {1, 2, d10}; }
template <class T11> struct H11 { T11 t11; }; int i11; int go11() { H11<int *> h11{i11}; H11<int *> k11 = {i11}; }
template <class T12, class D12> T12 f12(D12 d12) { return T12{d12}; } enum E12 { X12 }; enum class F12 { Y12 }; enum class G12 : int { };
int go12() { f12<int>(2.5); f12<int>('a'); f12<char>(300); f12<bool>(2); f12<E12>(X12); f12<F12>(F12::Y12); f12<G12>(3); f12<double>(1.5f); f12<float>(1.5); f12<int *>(nullptr); f12<long>(3); }
template <class T13, class D13> T13 f13(D13 d13) { return T13{d13}; } int go13() { f13<int *>(3); }
enum E14 { X14 }; enum class F14 { Y14 }; enum class G14 : int { }; enum H14 : short { Q14 }; enum class B8_14 : unsigned char { };
template <class T14, class D14> T14 f14(D14 d14) { return T14{d14}; }
int go14() { int i14 = 3; long l14 = 4; short s14 = 2; unsigned char c14 = 1; G14 g14{i14}; G14 g1_14 = G14{i14}; F14 f1_14{i14}; H14 h14{s14}; B8_14 b14{c14}; B8_14 b1_14{5}; f14<G14>(3); f14<F14>(4); f14<H14>(s14); f14<B8_14>(c14); f14<G14>(s14); f14<G14>(c14); }
struct It15 { int *p15; }; struct L15 { int a15 = 4; It15 b0_15() { return It15{&a15}; } };
int go15() { L15 l15; It15 b15 = l15.b0_15(); return *b15.p15 - 4; }
struct It16 { int *p16; }; struct L16 { int a16[2] = {4, 5}; It16 b0_16() { return It16{&a16[1]}; } };
int go16() { L16 l16; It16 b16 = l16.b0_16(); return *b16.p16 - 5; }
struct It17 { int *p17; }; struct L17 { int a17[2] = {4, 5}; It17 b0_17() { return It17{a17 + 1}; } };
int go17() { L17 l17; It17 b17 = l17.b0_17(); return *b17.p17 - 5; }
struct It18 { int *p18; }; struct L18 { int a18[2] = {4, 5}; It18 b0_18() { return It18{a18}; } };
int go18() { L18 l18; It18 b18 = l18.b0_18(); return *b18.p18 - 4; }
struct It19 { int *p19; }; struct L19 { int a19 = 4; It19 b0_19() { It19 r19; r19.p19 = &a19; return r19; } };
int go19() { L19 l19; It19 b19 = l19.b0_19(); return *b19.p19 - 4; }
struct It20 { int *p20; }; struct L20 { int a20 = 4; }; It20 b0_20(L20 &l20) { return It20{&l20.a20}; } It20 b1_20(L20 *l20) { return It20{&l20->a20}; }
int go20() { L20 l20; It20 b20 = b0_20(l20); It20 c20 = b1_20(&l20); return *b20.p20 - 4 + *c20.p20 - 4; }
struct A21 { virtual ~A21() { } int a21 = 1; }; struct B21 : virtual A21 { int b21 = 2; }; struct C21 : B21 { }; B21 *f21(A21 *p21) { return static_cast<B21 *>(p21); }
int go21() { return 0; }
struct A22 { virtual ~A22() { } int a22 = 1; }; struct B22 : virtual A22 { int b22 = 2; }; B22 &f22(A22 &p22) { return static_cast<B22 &>(p22); } B22 *g22(A22 *p22) { return (B22 *)p22; }
int go22() { return 0; }
struct A23 { virtual ~A23() { } int a23 = 1; }; struct B23 : virtual A23 { int b23 = 2; }; struct C23 : B23 { };
B23 &g23(A23 &p23) { return (B23 &)p23; } C23 *h23(A23 *p23) { return (C23 *)p23; } C23 &k23(A23 &p23) { return static_cast<C23 &>(p23); } const B23 *m23(const A23 *p23) { return (const B23 *)p23; } B23 *n23(const A23 *p23) { return (B23 *)p23; }
int go23() { return 0; }
struct A24 { int a24 = 1; }; struct B1_24 : A24 { }; struct B2_24 : A24 { }; struct D24 : B1_24, B2_24 { }; D24 *f24(A24 *p24) { return static_cast<D24 *>(p24); } D24 *g24(A24 *p24) { return (D24 *)p24; } D24 &h24(A24 &p24) { return static_cast<D24 &>(p24); } D24 &k24(A24 &p24) { return (D24 &)p24; }
int go24() { return 0; }
struct A25 { int a25 = 1; }; struct B1_25 : virtual A25 { }; struct B2_25 : A25 { }; struct D25 : B1_25, B2_25 { }; D25 *f25(A25 *p25) { return static_cast<D25 *>(p25); }
struct E25 : private A25 { }; E25 *g25(A25 *p25) { return static_cast<E25 *>(p25); } E25 *h25(A25 *p25) { return (E25 *)p25; } E25 &i25(A25 &p25) { return static_cast<E25 &>(p25); }
int go25() { return 0; }
struct W0_26 { virtual int f26(); virtual ~W0_26() { } }; struct V26 : W0_26 { int f26(); };
struct A26 : virtual V26 { int f26(); };
struct B26 : virtual V26 { int f26(); };
struct C26 : A26, B26 { };
struct W0_27 { virtual int f27(); virtual ~W0_27() { } }; struct V27 : W0_27 { };
struct A27 : virtual V27 { int f27(); };
struct B27 : virtual V27 { int f27(); };
struct C27 : A27, B27 { };
struct V28 { virtual int f28(); virtual int g28(); virtual ~V28() { } };
struct A28 : virtual V28 { int f28(); int g28(); };
struct B28 : virtual V28 { int f28(); int g28(); };
struct C28 : A28, B28 { int g28(); };
struct D28 : C28 { };
struct E28 : C28 { int f28(); };
struct F28 : A28, B28 { int f28(); int g28(); };
struct V29 { virtual int f29(); virtual ~V29() { } };
struct A29 : virtual V29 { int f29(); };
struct A1_29 : A29 { };
struct A2_29 : A29 { int f29(); };
struct C29 : A1_29, A2_29 { };
int main() { return 0; }
