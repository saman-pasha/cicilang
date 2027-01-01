#include <iterator>
extern "C" int printf(const char *, ...);
struct C1_1 { virtual int h1() { return 1; } virtual ~C1_1() { } }; struct C2_1 : virtual C1_1 { int h1() { return 2; } }; struct C3_1 : C1_1 { int h1() { return 3; } }; struct C6_1 : virtual C2_1, C3_1 { int k1 = 0; };
int go1() { C6_1 x1; C2_1 *a1 = &x1; C3_1 *b1 = &x1; C1_1 *c1 = a1, *d1 = b1; return a1->h1() * 1000 + b1->h1() * 100 + c1->h1() * 10 + d1->h1() - 2323 + (c1 == d1); }
struct C1_2 { virtual int h2() { return 1; } virtual ~C1_2() { } }; struct C2_2 : virtual C1_2 { int h2() { return 2; } }; struct C3_2 : C1_2 { int h2() { return 3; } }; struct C4_2 : virtual C1_2 { }; struct C6_2 : C4_2, C3_2, C2_2 { int k2 = 0; }; struct C7_2 : C6_2 { int h2() { return 7; } };
int go2() { C6_2 x2; C2_2 *a2 = &x2; C3_2 *b2 = &x2; C4_2 *e2 = &x2; C7_2 y2; C2_2 *a1_2 = &y2; C3_2 *b1_2 = &y2; return a2->h2() * 100 + b2->h2() * 10 + e2->h2() - 232 + a1_2->h2() + b1_2->h2() - 14; }
struct C1_3 { int c1_3 = 1; virtual int h3() { return 1; } virtual ~C1_3() { } }; struct C2_3 : virtual C1_3 { int c2_3 = 2; int h3() { return 2; } }; struct C3_3 : C1_3 { int c3_3 = 3; int h3() { return 3; } }; struct C6_3 : virtual C2_3, C3_3 { int k3 = 0; };
int go3() { C6_3 x3; C2_3 *a3 = &x3; C3_3 *b3 = &x3; C1_3 *c3 = a3, *d3 = b3; printf("%d %d %d %d\n", a3->h3(), b3->h3(), c3->h3(), d3->h3()); printf("%d %d %d\n", a3->c2_3, b3->c3_3, c3->c1_3); C1_3 *e3 = b3; C2_3 y3; C3_3 z3; C1_3 *f3 = &y3, *g3 = &z3; printf("%d %d %d\n", e3->h3(), f3->h3(), g3->h3()); return 0; }
struct C1_4 { int c1_4 = 1; virtual int h4() { return 1; } virtual ~C1_4() { } }; struct C2_4 : virtual C1_4 { int c2_4 = 2; int h4() { return 2; } }; struct C3_4 : C1_4 { int c3_4 = 3; int h4() { return 3; } }; struct C6_4 : C3_4, virtual C2_4 { int k4 = 0; }; struct C7_4 : C2_4, C3_4 { int j4 = 1; };
int go4() { C6_4 x4; C2_4 *a4 = &x4; C3_4 *b4 = &x4; C1_4 *c4 = a4, *d4 = b4; printf("%d %d %d %d\n", a4->h4(), b4->h4(), c4->h4(), d4->h4()); C7_4 y4; C2_4 *a1_4 = &y4; C3_4 *b1_4 = &y4; C1_4 *c1_4 = a1_4, *d1_4 = b1_4; printf("%d %d %d %d\n", a1_4->h4(), b1_4->h4(), c1_4->h4(), d1_4->h4()); return 0; }
struct IA5 { virtual int id5() = 0; virtual ~IA5() { } }; struct IB5 { virtual int id5() = 0; virtual ~IB5() { } }; struct ImplA5 : virtual IA5 { int id5() override { return 1; } }; struct ImplB5 : virtual IB5 { int id5() override { return 2; } }; struct Both5 : ImplA5, ImplB5 { };
int go5() { Both5 b5; IA5 *a5 = &b5; IB5 *c5 = &b5; ImplA5 *d5 = &b5; ImplB5 *e5 = &b5; printf("%d %d %d %d\n", a5->id5(), c5->id5(), d5->id5(), e5->id5()); return 0; }
struct IA6 { virtual int id6() = 0; virtual ~IA6() { } }; struct IB6 { virtual int id6() = 0; virtual ~IB6() { } }; struct ImplA6 : IA6 { int id6() override { return 1; } }; struct ImplB6 : IB6 { int id6() override { return 2; } }; struct Both6 : ImplA6, ImplB6 { };
int go6() { Both6 b6; IA6 *a6 = &b6; IB6 *c6 = &b6; ImplA6 *d6 = &b6; ImplB6 *e6 = &b6; printf("%d %d %d %d\n", a6->id6(), c6->id6(), d6->id6(), e6->id6()); return 0; }
struct IA7 { int x7 = 5; virtual int id7() = 0; virtual ~IA7() { } }; struct IB7 { int y7 = 6; virtual int id7() = 0; virtual ~IB7() { } }; struct ImplA7 : virtual IA7 { int p7 = 7; int id7() override { return x7 * p7; } }; struct ImplB7 : virtual IB7 { int q7 = 8; int id7() override { return y7 * q7; } }; struct Both7 : ImplA7, ImplB7 { }; struct More7 : Both7 { int id7() override { return 9; } };
int go7() { Both7 b7; IA7 *a7 = &b7; IB7 *c7 = &b7; ImplA7 *d7 = &b7; ImplB7 *e7 = &b7; printf("%d %d %d %d\n", a7->id7(), c7->id7(), d7->id7(), e7->id7()); More7 m7; a7 = &m7; c7 = &m7; d7 = &m7; e7 = &m7; printf("%d %d %d %d\n", a7->id7(), c7->id7(), d7->id7(), e7->id7()); return 0; }
struct L8 { int n8; L8(int k8 = 3) : n8(k8) { } virtual int get() const { return n8; } virtual ~L8() { } }; struct L1_8 : L8 { L1_8() : L8(11) { } int get() const override { return n8 + 1; } }; struct L2_8 : L8 { L2_8() : L8(22) { } int get() const override { return n8 + 2; } }; struct T8 : L1_8, L2_8 { }; struct V1_8 : virtual L8 { V1_8() { } int get() const override { return n8 + 5; } }; struct U8 : V1_8, L1_8 { U8() : L8(7) { } };
int go8() { T8 t8; L1_8 *a8 = &t8; L2_8 *b8 = &t8; L8 *c8 = a8, *d8 = b8; printf("%d %d %d %d\n", a8->get(), b8->get(), c8->get(), d8->get()); U8 u8; V1_8 *v8 = &u8; L1_8 *w8 = &u8; L8 *x8 = v8, *y8 = w8; printf("%d %d %d %d\n", v8->get(), w8->get(), x8->get(), y8->get()); return 0; }
template <class B9, class D9> void in9(D9 *d9) { if constexpr (__is_convertible_to(D9 *, B9 *)) printf("y "); else printf("n "); }
struct C0_9 { int a9 = 1; }; struct C1_9 : C0_9 { C1_9() { in9<C0_9>(this); in9<C1_9>(this); } void m9() { in9<C0_9>(this); } };
int go9() { C1_9 x9; x9.m9(); in9<C0_9>(&x9); printf("\n"); return 0; }
template <class T10> concept HF10 = requires(T10 &t10) { t10.f10(); };
template <class B10, class D10> void in10(D10 *d10) { if constexpr (__is_convertible_to(D10 *, B10 *)) { B10 *b10 = d10; if constexpr (HF10<B10>) printf("%d ", b10->f10()); else printf("x "); } else printf("n "); }
struct C0_10 { int a10 = 1; int f10() { return a10; } }; struct C1_10 : C0_10 { C1_10() { in10<C0_10>(this); in10<C1_10>(this); } virtual int f10() { return 2; } void m10() { in10<C0_10>(this); } };
int go10() { C1_10 x10; x10.m10(); in10<C0_10>(&x10); printf("\n"); return 0; }
template <class T11> concept HF11 = requires(T11 &t11) { t11.f11(); };
template <class B11, class D11> void in11(D11 *d11) { if constexpr (HF11<B11>) printf("f "); else printf("x "); }
struct C0_11 { int a11 = 1; int f11() { return a11; } }; struct C1_11 : C0_11 { C1_11() { in11<C0_11>(this); in11<C1_11>(this); } virtual int f11() { return 2; } void m11() { in11<C0_11>(this); } };
int go11() { C1_11 x11; x11.m11(); in11<C0_11>(&x11); in11<C0_11>(&x11); printf("\n"); return 0; }
struct C0_12 { int a12 = 1; }; struct C1_12 : C0_12 { int k12 = 2; C1_12() { auto p12 = this; static_assert(__is_same(decltype(p12), C1_12 *)); static_assert(__is_same(decltype(this), C1_12 *)); auto &r12 = *this; static_assert(__is_same(decltype(r12), C1_12 &)); static_assert(__is_same(decltype(*this), C1_12 &)); static_assert(__is_convertible(decltype(this), C0_12 *)); static_assert(__is_same(decltype((k12)), int &)); }
  ~C1_12() { auto p12 = this; static_assert(__is_same(decltype(p12), C1_12 *)); static_assert(__is_same(decltype(this), C1_12 *)); auto &r12 = *this; static_assert(__is_same(decltype(r12), C1_12 &)); static_assert(__is_same(decltype(*this), C1_12 &)); static_assert(__is_convertible(decltype(*this), C0_12 &)); } };
int go12() { C1_12 x12; return x12.k12 - 2; }
struct C0_13 { int a13 = 1; }; struct C2_13 { int z13 = 3; }; template <class T13> struct W13 { using type = T13; static constexpr int v13 = 1; }; template <> struct W13<struct C1_13> { static constexpr int v13 = 7; }; template <class T13> int w13(T13 *) { return W13<T13>::v13; } template <class T13> int ov13(T13 *) { return 1; } int ov13(C0_13 *) { return 2; } template <class T13> int pick13(const T13 &) { return sizeof(T13); }
struct C1_13 : C0_13, C2_13 { int s13 = 0; C1_13() { s13 = w13(this) * 10 + ov13(this) + pick13(*this); } ~C1_13() { s13 = w13(this); } }; int go13() { C1_13 x13; return x13.s13 - 71 - 12; }
struct S14 { int v14; friend int size(const S14& p14) { return p14.v14; } };
struct S2_14 { int v14; }; int size(const S2_14& p14) { return p14.v14; }
int go14() { S14 s14{3}; S2_14 t14{4}; auto x14 = size(s14); auto y14 = size(t14); static_assert(__is_same(decltype(size(t14)), int)); return x14 - 3 + y14 - 4 + (int)std::size("ab") - 3; }
struct S2_15 { int v15; }; int size(const S2_15& p15) { return p15.v15; } struct S3_15 { int v15; }; int size(const S3_15& p15) { return p15.v15; }
int go15() { S2_15 t15{4}; auto y15 = size(t15); return y15 - 4 + (int)std::size("ab") - 3; }
struct S16 { int v16; friend int size(const S16& p16) { return p16.v16; } };
int go16() { S16 s16{3}; return size(s16) - 3 + (int)std::size("ab") - 3; }
struct S17 { int v17; friend int size(const S17& p17) { return p17.v17; } }; struct S4_17 { int v17; friend int size(const S4_17& p17) { return p17.v17; } };
int go17() { S17 s17{3}; return size(s17) - 3 + (int)std::size("ab") - 3; }
struct A18 { virtual ~A18() { } int a18 = 1; }; struct A1_18 : A18 { }; struct B18 : virtual A1_18 { int b18 = 2; }; template <class S18, class D18> int up18(D18 &d18) { S18 *b18 = &d18; if constexpr (requires { static_cast<D18 *>(b18); }) return static_cast<D18 *>(b18) == &d18; else return 7; }
int go18() { B18 b18; A1_18 a18; return up18<A1_18>(b18) * 10 + up18<A18>(b18) - 77; }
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
}
