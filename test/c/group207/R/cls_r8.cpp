extern "C" int printf(const char *, ...);
template <class R1> struct G1 { R1 r1; G1(R1 x1) : r1(x1) {} }; template <class R1> using H1 = G1<R1>;
int go1() { H1 g1(3); return g1.r1; }
template <class R2> struct G2 { R2 r2; G2(R2 x2) : r2(x2) {} }; template <class R2> using H2 = G2<R2>;
int go2() { H2 g2 = 3; H2 k2{4}; return g2.r2 + H2(5).r2 + k2.r2; }
template <class R3> struct G3 { R3 r3; explicit G3(R3 x3) : r3(x3) {} ~G3() { r3(); } }; template <class R3> using H3 = G3<R3>; int n3;
int go3() { { H3 g3([&] { n3 += 5; }); } return n3; }
template <class R4> struct G4 { R4 r4; explicit G4(R4 x4) : r4(x4) {} ~G4() { r4(); } }; int n4;
int go4() { { G4 g4([&] { n4 += 5; }); } return n4; }
template <class A5, class B5> struct P5 { A5 a5; B5 b5; P5(A5 x5, B5 y5) : a5(x5), b5(y5) {} }; template <class T5> using Q5 = P5<T5, int>; template <class T5, class U5> using W5 = P5<U5, T5>;
int go5() { Q5 q5(3L, 4); W5 w5('a', 5); return sizeof(q5) + sizeof(w5.a5) + q5.b5; }
struct A6 {}; struct B6 : A6 { using A6::A6; B6(int) {} int k6 = 3; };
int go6() { B6 b6; return b6.k6; }
struct A7 { int z7 = 4; A7() = default; A7(char) {} }; struct B7 : A7 { using A7::A7; B7(int) {} int k7 = 3; };
int go7() { B7 b7; B7 c7('x'); return b7.k7 * 10 + b7.z7 + c7.k7; }
struct Q8 { int v8; Q8() : v8(6) {} }; struct A8 { Q8 q8; }; struct B8 : A8 { using A8::A8; B8(int) {} int k8 = 3; };
int go8() { B8 b8; B8 *p8 = new B8; int r8 = p8->k8 + p8->q8.v8; delete p8; return b8.k8 * 10 + b8.q8.v8 + r8; }
template <class T9> struct A9 { T9 t9{}; }; template <class T9> struct B9 : A9<T9> { using A9<T9>::A9; B9(T9 x9) { this->t9 = x9; } int k9 = 3; };
int go9() { B9<int> b9; B9<int> c9(4); return b9.k9 * 10 + b9.t9 + c9.t9; }
template<class T10> class Fr10 { friend T10; int sec10 = 7; }; struct Fd10 { int g10(Fr10<Fd10> &f10) { return f10.sec10; } };
int go10() { Fr10<Fd10> f10; return Fd10().g10(f10); }
struct Fd11; class Fr11 { friend Fd11; int sec11 = 7; }; struct Fd11 { int g11(Fr11 &f11) { return f11.sec11; } };
int go11() { Fr11 f11; return Fd11().g11(f11); }
struct H12 { struct Fd12; }; template <class T12> class Fr12 { friend typename T12::Fd12; int sec12 = 7; }; struct H12::Fd12 { int g12(Fr12<H12> &f12) { return f12.sec12; } };
int go12() { Fr12<H12> f12; return H12::Fd12().g12(f12); }
template<class T13> class Fr13 { friend T13; int sec13 = 7; public: int q13() { return sec13; } };
int go13() { Fr13<int> f13; return f13.q13(); }
template <class T14> struct Fd14; template<class T14> class Fr14 { friend Fd14<T14>; int sec14 = 7; }; template <class T14> struct Fd14 { int g14(Fr14<T14> &f14) { return f14.sec14; } };
int go14() { Fr14<int> f14; return Fd14<int>().g14(f14); }
struct H15 { struct Fd15; }; class Fr15 { friend H15::Fd15; int sec15 = 7; }; struct H15::Fd15 { int g15(Fr15 &f15) { return f15.sec15; } };
int go15() { Fr15 f15; return H15::Fd15().g15(f15); }
struct H16 { struct Fd16 { template <class F16> int g16(F16 &f16) { return f16.sec16; } }; }; template <class T16> class Fr16 { friend typename T16::Fd16; int sec16 = 7; }; 
int go16() { Fr16<H16> f16; return H16::Fd16().g16(f16); }
struct H17 { struct Fd17; }; template <class T17> class Fr17 { int sec17 = 7; public: int k17 = 3; }; struct H17::Fd17 { int g17(Fr17<H17> &f17) { return f17.k17; } };
int go17() { Fr17<H17> f17; return H17::Fd17().g17(f17); }
struct H18 { struct Fd18; }; template <class T18> class Fr18 { friend class H18::Fd18; int sec18 = 7; public: int k18 = 3; }; struct H18::Fd18 { int g18(Fr18<H18> &f18) { return f18.sec18; } };
int go18() { Fr18<H18> f18; return H18::Fd18().g18(f18); }
struct H19 { struct Fd19; }; template <class T19> struct Fr19 { typename T19::Fd19 *p19; int k19 = 3; }; struct H19::Fd19 { int g19(Fr19<H19> &f19) { return f19.k19; } };
int go19() { Fr19<H19> f19; return H19::Fd19().g19(f19); }
struct H20 { struct Fd20; int z20; }; template <class T20> struct Fr20 { typename T20::Fd20 *p20; int k20 = 3; }; struct H20::Fd20 { int g20(Fr20<H20> &f20) { return f20.k20; } };
int go20() { Fr20<H20> f20; return H20::Fd20().g20(f20); }
struct H21 { struct Fd21 { template <class F21> int g21(F21 &f21) { return f21.sec21; } }; }; class Fr21 { friend H21::Fd21; int sec21 = 7; }; 
int go21() { Fr21 f21; return H21::Fd21().g21(f21); }
struct H22 { struct Fd22 { template <class F22> int g22(F22 &f22) { return f22.sec22; } }; }; template <class T22> class Fr22 { friend H22::Fd22; int sec22 = 7; }; 
int go22() { Fr22<H22> f22; return H22::Fd22().g22(f22); }
struct Fd23 { template <class F23> int g23(F23 &f23) { return f23.sec23; } }; template <class T23> class Fr23 { friend T23; int sec23 = 7; }; 
int go23() { Fr23<Fd23> f23; return Fd23().g23(f23); }
struct H24 { struct Fd24 { template <class F24> int g24(F24 &f24) { return f24.sec24; } }; }; template <class T24> class Fr24 { friend T24; int sec24 = 7; }; 
int go24() { Fr24<H24::Fd24> f24; return H24::Fd24().g24(f24); }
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
}
