extern "C" int printf(const char *, ...);
template<class T1,class=void> struct F1 { static int p1(){ return 1; } }; template<class T1> struct F1<T1,typename T1::tag1> { static int p1(){ return 7; } };
struct M1 { using tag1=void; };
int go1(){ return F1<M1>::p1(); }
template<class T2,class U2=void> struct F2 { static int p2(){ return 1; } }; template<class T2> struct F2<T2,typename T2::tag2> { static int p2(){ return 7; } };
struct M2 { using tag2=void; };
int go2(){ return F2<M2>::p2() * 10 + F2<M2, void>::p2(); }
template<class T3,class U3=int> struct F3 { static int p3(){ return 1; } }; template<class T3> struct F3<T3,typename T3::tag3> { static int p3(){ return 7; } };
struct M3 { using tag3=int; };
int go3(){ return F3<M3>::p3(); }
template<class T4,class U4=int> struct F4 { static int p4(){ return 1; } }; template<class T4> struct F4<T4,typename T4::tag4> { static int p4(){ return 7; } };
struct M4 { typedef int tag4; }; struct N4 { };
int go4(){ return F4<M4>::p4() * 10 + F4<N4>::p4(); }
struct Q5 { int v5,w5; }; namespace b5 { struct Q5 { int z5; }; Q5 go5(int q5){ return {q5}; } Q5 *gp5() { static Q5 q5{6}; return &q5; } Q5 &gr5() { return *gp5(); } struct H5 { Q5 q5; }; }
int go5(){ auto x5=b5::go5(4); auto *p5 = b5::gp5(); auto &r5 = b5::gr5(); const auto c5 = b5::go5(2); b5::H5 h5{{3}}; auto m5 = h5.q5; auto [e5] = b5::go5(1); b5::Q5 ks5[] = {b5::go5(1), b5::go5(2)}; for (auto k5 : ks5) x5.z5 += k5.z5; Q5 q5{1, 2}; auto z5 = q5; return x5.z5 + p5->z5 + r5.z5 + c5.z5 + m5.z5 + e5 + z5.w5; }
namespace x6 { struct A6 { int i6=1; }; struct B6 { int i6=2; A6 a6; }; } namespace y6 { using A6=x6::B6; A6 make6(){ return A6{7,{8}}; } int g6() { auto a6 = make6(); return a6.i6; } }
namespace z6 { typedef int A6; A6 f6() { return 3; } }
int go6(){ auto q6=y6::make6(); auto w6 = z6::f6(); x6::A6 a6; auto b6 = a6; return q6.a6.i6 * 10 + y6::g6() + w6 + b6.i6; }
namespace p7 { struct N7 { int v7() { return 1; } }; N7 mk7() { return {}; } } namespace q7 { struct N7 { int v7() { return 2; } }; N7 mk7() { return {}; } auto both7() { auto a7 = p7::mk7(); auto b7 = mk7(); return a7.v7() * 10 + b7.v7(); } }
struct W7 { auto f7() { auto a7 = q7::mk7(); return a7.v7(); } }; template <class T7> int t7(T7 x7) { auto y7 = x7; return y7.v7(); }
int go7() { return q7::both7() + W7().f7() + t7(p7::mk7()) + t7(q7::mk7()); }
namespace p8 { struct A8 { int v8; A8(int v8):v8(v8){} }; namespace c8 { struct A8 : p8::A8 { A8(int v8):p8::A8(v8*2){} }; } }
int go8(){ p8::c8::A8 a8(3); return a8.v8; }
namespace a9 { struct X9 { int n9=0; X9(){} }; namespace b9 { struct X9 : a9::X9 { X9(int):a9::X9(){ n9=4; } X9(char) : X9(1) { n9++; } }; } }
int go9(){ a9::b9::X9 x9(1), y9('c'); return x9.n9 * 10 + y9.n9; }
namespace io10 { struct S10 { int all10(int i10){ return 1+i10; } }; namespace up10 { struct S10 : io10::S10 { using io10::S10::all10; int all10(bool b10){ return all10(b10?10:20); } }; } }
int go10(){ io10::up10::S10 u10; return u10.all10(true); }
struct X11 { int n11; X11(int a11) : n11(a11) {} int f11(int) { return n11; } int m11 = 7; }; namespace q11 { struct X11 : ::X11 { X11() : ::X11(4) {} X11(int a11) : ::X11(a11 + 1) {} using ::X11::f11; using ::X11::m11; int f11(char *) { return 9; } int g11() { return m11; } }; struct Y11 : X11 { Y11() : X11(5) {} }; }
int go11(){ q11::X11 x11; q11::X11 y11(6); q11::Y11 z11; return x11.f11(1) + y11.f11(1) * 2 + z11.n11 + z11.f11(nullptr) + x11.g11(); }
template<class T12> int r12(const T12&){ return 0; }
namespace u12 { struct C12{}; int r12(const C12&){ return 5; } struct D12{}; }
int go12(){ return r12(u12::D12{}); }
template<class T13> int r13(const T13&){ return 0; }
namespace u13 { struct C13{}; int r13(const C13&){ return 5; } struct D13{}; }
int go13(){ u13::D13 d13; return r13(d13); }
template<class T14> int r14(const T14&){ return 0; }
namespace u14 { struct C14{ int i14; }; int r14(const C14&){ return 5; } struct D14{ int k14; }; }
int go14(){ return r14(u14::D14{}) + r14(u14::C14{}); }
template<class T15> int r15(T15){ return 0; }
namespace u15 { struct C15{ C15(int) {} C15(C15 *) {} }; int r15(C15){ return 5; } struct D15{ int k15; }; }
int go15(){ return r15(u15::D15{}) + r15(u15::C15{1}); }
int r16(...){ return 0; }
namespace u16 { struct C16{ }; int r16(C16){ return 5; } int r16(C16 *){ return 6; } struct D16{ int k16; }; }
int go16(){ u16::D16 d16; return r16(u16::D16{}) + r16(u16::C16{}) + r16(&d16); }
namespace f17 { int pr17(int i17,int j17){ return i17+j17; } } namespace s17 { using f17::pr17; int pr17(double){ return 2; } }
int go17(){ return s17::pr17(1,9) + s17::pr17(2.5); }
namespace p18 { int f18(int,int=0){ return 1; } } namespace c18 { int f18(double){ return 2; } using p18::f18; }
int go18(){ return c18::f18(1.5)*10+c18::f18(1,2); }
namespace g19 { int h19(char) { return 1; } int h19(char *) { return 7; } } int h19(int) { return 2; } using g19::h19;
int go19(){ return ::h19('a') * 100 + ::h19(1) * 10 + h19(nullptr); }
namespace a20 { int k20(int) { return 1; } } namespace b20 { int k20(char) { return 2; } using a20::k20; namespace in20 { int k20(long) { return 3; } } int u20() { return k20(1) * 10 + k20('c'); } }
int go20(){ int (*p20)(char) = b20::k20; int (*q20)(int) = &b20::k20; return b20::u20() + b20::k20(4) + p20('a') + q20(1) + b20::in20::k20(3); }
namespace f21 { int pr21(int i21,int j21){ return i21+j21; } } namespace s21 { using f21::pr21; int pr21(double){ return 2; } }
int go21(){ return s21::pr21(1,9); }
namespace f22 { int pr22(int i22,int j22){ return i22+j22; } } namespace s22 { using f22::pr22; int pr22(double){ return 2; } }
int go22(){ return s22::pr22(2.5); }
namespace a23 { int k23(int) { return 1; } } namespace b23 { int k23(char) { return 2; } using a23::k23; }
int go23(){ int (*p23)(char) = b23::k23; return p23('c'); }
namespace a24 { int k24(int) { return 1; } } namespace b24 { int k24(char) { return 2; } using a24::k24; }
int go24(){ int (*q24)(int) = &b24::k24; return q24(1); }
int k25(char) { return 2; } namespace a25 { int k25(int) { return 1; } } using a25::k25; 
int go25(){ int (*q25)(int) = &::k25; int (*p25)(int) = k25; int (*r25)(char) = k25; return q25(1) * 100 + p25(1) * 10 + r25('c'); }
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
