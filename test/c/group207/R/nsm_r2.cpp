extern "C" int printf(const char *, ...);
struct P1 { int f1() const { return 4; } }; namespace q1 { struct P1 : ::P1 { int f1() const { return 9; } }; }
int go1(){ q1::P1 p1; const q1::P1 *r1 = &p1; return p1.::P1::f1() + r1->::P1::f1() * 10; }
struct P2 { int f2() const { return 4; } int k2 = 1; }; namespace q2 { struct P2 : ::P2 { int f2() const { return 9; } int k2 = 2; int t2() { return this->P2::f2() + P2::f2() + this->::P2::f2() + P2::k2; } }; }
int go2(){ q2::P2 p2; return p2.P2::f2() + p2.t2(); }
struct A3 { int b3(){ return 4; } }; struct B3 : A3 { using Base3=A3; int b3(){ return 5; } }; struct C3 : B3 { int b3() { return 6; } };
int go3(){ B3 v3; C3 c3; return v3.Base3::b3() + c3.Base3::b3() * 10 + c3.B3::b3(); }
template<class T4> struct A4 { int b4(){ return 4; } }; struct B4 : A4<int> { int b4(){ return 5; } };
int go4(){ B4 v4; B4 *p4 = &v4; return v4.A4::b4() + p4->A4::b4() * 10 + v4.A4<int>::b4(); }
struct S5 { mutable int a5; int b5; };
int go5(){ const auto [a5,b5]=S5{1,2}; const S5 s5{3, 4}; auto &[c5, d5] = s5; a5=5; c5 = 6; static_assert(__is_same(decltype(a5), int)); static_assert(__is_same(decltype(b5), const int)); return a5+b5+c5+d5+s5.a5; }
namespace a6 { template<class T6> struct W6; } template<class T6> struct a6::W6 { int f6(){ return 2; } };
int go6(){ a6::W6<char> y6; return y6.f6(); }
namespace a7 { struct W7; namespace d7 { struct V7; } } struct a7::W7 { int f7(){return 2;} }; struct a7::d7::V7 : a7::W7 { int g7(){ return f7()+1; } };
int go7(){ a7::W7 y7; a7::d7::V7 v7; return y7.f7()*10+v7.g7(); }
struct M8 { using I8=int; }; M8 m8;
int go8(){ decltype(m8)::I8 i8=0; return i8; }
int go9(){ struct P9 { int e9; int s9(){ return e9; } }; P9 p9{4}; int P9::*d9=&P9::e9; int (P9::*q9)()=&P9::s9; return (p9.*q9)()+p9.*d9; }
enum class C10 { R10, G10 }; struct L10 { using C10::G10; };
int go10(){ return (int)L10::G10; }
struct F11 { int o11; int operator()(int a11) const { return a11+o11; } };
int go11(){ F11 c11{2}, d11{3}; int x11=1; return (x11?d11:c11)(4) + (c11=d11)(4) + (x11, c11)(1); }
struct M12 { using I12=int; static int v12; template <class T12> struct Q12 { T12 q12; }; struct N12 { using J12 = long; }; int operator()(int a12) { return a12; } }; int M12::v12 = 4; M12 m12;
int go12(){ decltype(m12)::I12 i12=2; decltype(m12)::v12 = 5; int k12 = decltype(m12)::v12 * i12; decltype(m12)::Q12<int> q12{3}; decltype(m12)::N12::J12 j12 = 6; decltype(m12)::I12 *p12 = &i12; for (decltype(m12)::I12 z12 = 0; z12 < 2; z12++) k12++; return i12 + k12 + q12.q12 + j12 + *p12; }
int go13(){ struct P13 { int e13; int s13(){ return e13; } }; P13 p13{4}; int P13::*d13=&P13::e13; int (P13::*q13)()=&P13::s13; typedef int (P13::*T13)(); T13 t13 = &P13::s13; return (p13.*q13)()+p13.*d13 + ((&p13)->*t13)(); }
namespace a14 { struct P14 { int e14 = 1; int s14(){ return e14; } }; int f14() { P14 p14; int P14::*d14=&P14::e14; int (P14::*q14)()=&P14::s14; return (p14.*q14)()+p14.*d14; } } namespace b14 { struct P14 { int e14 = 2; int s14(){ return e14; } }; int f14() { P14 p14; int P14::*d14=&P14::e14; int (P14::*q14)()=&P14::s14; return (p14.*q14)()+p14.*d14; } }
int go14(){ return a14::f14() * 10 + b14::f14(); }
enum class C15 { R15, G15 }; struct L15 { using C15::G15; static int f15() { return (int)G15; } using enum C15; };
int go15(){ return (int)L15::G15 + (int)L15::R15 + L15::f15() + (int)L15().G15; }
struct F16 { int o16; int operator()(int a16) const { return a16+o16; } };
int go16(){ F16 c16{2}, d16{3}; int x16=1; int s16 = (x16?d16:c16)(4); s16 += (c16=d16)(4); s16 += (x16, c16)(1); s16 += (++x16 ? c16 : d16)(1); return s16; }
enum class C17 { R17, G17, B17 = 7 }; namespace n17 { enum E17 { X17 = 3, Y17 }; enum class F17 : char { P17 = 9 }; }
struct L17 { using C17::G17; using n17::E17::Y17; using n17::F17::P17; int g17() { return (int)G17 + Y17 + (int)P17; } }; template <class T17> struct Q17 { using C17::B17; T17 t17 = (T17)B17; };
int go17(){ L17 l17; switch (C17::G17) { case L17::G17: break; default: return 1; } return (int)L17::G17 + l17.Y17 + l17.g17() + Q17<int>().t17 + (int)Q17<char>::B17; }
template<class T18> int r18(const T18&){ return 0; }
namespace u18 { struct C18{}; int r18(const C18&){ return 5; } struct D18{}; struct E18 : C18{}; }
int go18(){ return r18(u18::D18{}) * 10 + r18(u18::C18{}) + r18(u18::E18{}); }
template<class T19,class=void> struct F19 { static int p19(){ return 1; } }; template<class T19> struct F19<T19,typename T19::tag19> { static int p19(){ return 7; } };
struct M19 { using tag19=void; }; struct N19 { using tag19=int; };
int go19(){ return F19<M19>::p19() * 10 + F19<N19>::p19(); }
struct S20 { int f20(){ return 1; } int f20() const { return 2; } int h20() const { return S20::f20() + this->S20::f20(); } int k20() { return S20::f20(); } };
int go20(){ const S20 c20; S20 d20; return c20.h20() + d20.h20() * 10 + d20.k20(); }
namespace m21 { struct M21 { int d21; }; } namespace n21 { using M21=m21::M21; int g21(M21 a21){ return a21.d21; } M21 h21() { return {5}; } struct T21 { M21 m21; }; }
int go21(){ n21::T21 t21{{7}}; return n21::g21({4}) + n21::h21().d21 + t21.m21.d21; }
namespace x22 { struct A22 { int i22=1; }; struct B22 { int i22=2; A22 a22; }; A22 make22(){ return {5}; } } namespace y22 { using A22=x22::B22; A22 make22(){ return A22{7,{8}}; } }
int go22(){ auto q22=y22::make22(); return q22.a22.i22; }
struct Q23 { int v23,w23; }; namespace b23 { struct Q23 { int z23; }; Q23 go23(int q23){ return {q23}; } }
int go23(){ auto x23=b23::go23(4); return x23.z23; }
struct K24 { int d24; }; namespace k24 { using K24=::K24; int g24(K24 a24){ return a24.d24; } }
int go24(){ return k24::g24(K24{4}); }
enum class C25 { R25, G25 }; struct L25 { using C25::G25; static int f25() { return (int)G25; } using enum C25; }; struct M25 { using enum C25; using C25::R25; }; template <class T25> struct N25 { using C25::R25; using enum C25; T25 t25 = (T25)G25; }; struct O25 { using C25::G25; struct I25 { using C25::G25; }; };
int go25(){ return (int)L25::G25 + (int)L25::R25 + L25::f25() + (int)L25().G25 + (int)M25::G25 + N25<int>().t25 + (int)O25::G25 + (int)O25::I25::G25; }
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
}
