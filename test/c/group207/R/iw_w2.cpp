extern "C" int printf(const char *, ...);
struct B1; int f1(B1 *p1) { return p1->x1; } struct B1 { int x1; };
int go1() {}
struct B2; struct A2 { B2 *p2; int f2(); }; struct B2 { int x2; }; int A2::f2() { return p2->x2; }
int go2() {}
struct B3; struct A3 { B3 *p3; int f3() { return p3->x3; } }; int go3() { }
struct A4 { struct B4; B4 *p4; int f4() { return p4->x4; } struct B4 { int x4; }; }; int go4() { }
struct A5 { struct B5; B5 *p5; int f5() { return p5->x5; } }; struct A5::B5 { int x5; }; int go5() { }
struct B6; template <class T6> struct A6 { B6 *p6; int f6() { return p6->x6; } }; struct B6 { int x6; }; int go6() { A6<int> a6; }
struct B7; template <class T7> struct A7 { T7 *p7; int f7() { return p7->x7; } }; struct B7 { int x7; }; int go7() { A7<B7> a7; a7.f7(); }
struct B8;
int f8(B8 *p8) { return p8->x8; }
struct B8 { int x8; };
int go8() {}
struct A9 { struct B9; B9 *p9;
  int f9() { return p9->x9; } };
struct A9::B9 { int x9; };
int go9() { }
struct B10;
template <class T10> struct A10 { B10 *p10; int f10() { return p10->x10; } };
struct B10 { int x10; };
int go10() { A10<int> a10; }
namespace n11 { struct B11; int f11(B11 *p11) { return p11->x11; }
struct B11 { int x11; }; }
int go11() { }
struct B12; extern B12 b12;
int k12 = b12.x12;
struct B12 { int x12; };
int go12() { }
struct B13;
struct A13 { B13 b13; };
struct B13 { int x13; };
int go13() { }
struct B14;
B14 f14();
int g14() { return f14().x14; }
int h14() { f14(); return 0; }
struct B14 { int x14; };
int go14() { }
struct O15 {
  struct B15;
  B15 *p15;
  int f1_15() { return p15->x15; }
  int f2_15() { B15 b15; return 0; }
  int f3_15() { return sizeof(B15); }
  B15 *f4_15() { return new B15; }
  int f5_15(B15 b15) { return 0; }
  B15 f6_15() { }
  int f7_15(B15 &b15) { return b15.g15(); }
  B15 m15;
  struct C15 { B15 *q15; int h15() { return q15->x15; } };
};
struct O15::B15 { int x15; int g15(); };
int go15() { }
namespace b16 { struct S16{ int k16; }; int v16; } using namespace b16; struct S16 { }; int v16;
S16 s16; int w16 = v16; int go16() { S16 t16; v16 = 1; ::v16 = 2; b16::v16 = 3; ::S16 u16; }
namespace n17 { int v17=1; namespace m17 { int v17=2; struct K17 { int v17=3; static int s17; static int t17; static int u17; static int w17; static int f17(); int g17(); static int h17(int); }; int K17::s17=v17; int K17::t17 = f17(); int K17::u17 = g17(); int K17::w17 = h17(v17); } }
int go17(){ return n17::m17::K17::s17-2; }
struct K18 { int v18; static int s18; static int t18; static int w18; int g18(); static int h18(int); }; int v18 = 1; int K18::s18 = v18; int K18::t18 = K18::v18; int K18::w18 = sizeof(v18) + h18(v18);
int go18() { }
class A19 { public: int p19=0; static int q19; A19(); void m19(A19); }; class B19 : A19 { void m19(A19 a19); A19 *z19; }; class C19 : public B19 { public: int f19(A19 a19){ return a19.p19; } A19 *q19; int g19() { A19 x19; return sizeof(A19); } ::A19 ok19; struct N19 { A19 n19; }; };
struct D19 : B19 { A19 f19(); friend void fr19(A19); void h19(::A19); };
int go19(){ return 0; }
int main() { return 0; }
