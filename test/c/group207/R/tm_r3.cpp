extern "C" int printf(const char *, ...);
int n1=0; struct R1{ R1(){++n1;} };
template<class D1> struct B1{ static inline const R1 reg1{}; B1(){ (void)&reg1; } };
struct X1:B1<X1>{}; int go1(){ X1 x1; return n1; }
int n2=0; template<class D2> int m2(){ return D2{}.v2; }
template<class D2> struct Reg2{ Reg2(){ n2+=1; f2=m2<D2>; } int(*f2)(); };
template<class D2> struct B2{ static inline const Reg2<D2> reg2{}; B2(){ (void)&reg2; } };
struct X2:B2<X2>{ int v2=3; }; int go2(){ return n2; }
int n3=0; struct R3{ R3(){++n3;} };
template<class D3> struct B3{ static inline const R3 reg3{}; void f3() { (void)&reg3; } }; template<class D3> struct C3{ static R3 reg3; void f3() { (void)&reg3; } }; template <class D3> R3 C3<D3>::reg3;
struct X3:B3<X3>{}; int go3(){ X3 x3; int a3 = n3; x3.f3(); C3<int> c3; int b3 = n3; c3.f3(); return n3 * 10 + a3 + b3; }
int n4=0; struct R4{ int k4; R4(int k4) : k4(k4) {++n4;} };
template<class D4> struct B4{ static inline R4 reg4{sizeof(D4)}; int g4() { return reg4.k4; } }; template <class D4> struct E4 { static inline int z4 = ++n4; int h4() { return 3; } };
int go4(){ B4<int> x4; B4<char> y4; E4<int> e4; return x4.g4() * 10 + n4 + e4.h4() * 100 - 300; }
int n5=0; struct R5{ R5(){++n5;} };
template<class D5> struct B5{ static inline const R5 reg5{}; void f5() { (void)&reg5; } };
int go5(){ B5<int> x5; int a5 = n5; x5.f5(); return n5 * 10 + a5; }
int n6=0; struct R6{ R6(){++n6;} };
template<class D6> struct C6{ static R6 reg6; void f6() { (void)&reg6; } }; template <class D6> R6 C6<D6>::reg6;
int go6(){ C6<int> c6; int b6 = n6; c6.f6(); return n6 * 10 + b6; }
int n7=0; struct R7{ R7(){++n7;} };
template<class D7> struct B7{ static inline const R7 reg7{}; void f7() { } };
int go7(){ B7<int> x7; x7.f7(); return n7; }
int n8=0; struct R8{ R8(){++n8;} };
template<class D8> struct C8{ static R8 reg8; void f8() { } }; template <class D8> R8 C8<D8>::reg8;
int go8(){ C8<int> c8; c8.f8(); return n8; }
int n9=0; struct R9{ R9(){++n9;} };
template<class D9> struct B9{ static inline const R9 reg9{}; void f9() { (void)&reg9; } };
struct X9 : B9<X9> { };
int go9(){ X9 x9; int a9 = n9; x9.f9(); return n9 * 10 + a9; }
int n10=0; struct R10{ R10(){++n10;} };
template<class D10> struct B10{ static inline R10 reg10{}; void f10() { (void)&reg10; } };
int go10(){ B10<int> x10; int a10 = n10; x10.f10(); return n10 * 10 + a10; }
int n11=0; struct R11{ R11(){++n11;} };
template<class D11> struct B11{ static inline const R11 reg11; void f11() { (void)&reg11; } };
int go11(){ B11<int> x11; int a11 = n11; x11.f11(); return n11 * 10 + a11; }
int n12=0; struct R12{ R12(){++n12;} int k12 = 3; };
template<class D12> struct B12{ static inline const R12 reg12{}; int f12() { return reg12.k12; } };
int go12(){ B12<int> x12; int a12 = n12; int b12 = x12.f12(); return n12 * 10 + a12 + b12; }
int n13=0; struct R13{ R13(){++n13;} int k13 = 3; }; void g13(const void *) { }
template<class D13> struct B13{ static inline const R13 reg13{}; void f13() { g13(&reg13); } };
int go13(){ B13<int> x13; int a13 = n13; x13.f13(); return n13 * 10 + a13; }
int n14=0; struct R14{ R14(){++n14;} int k14 = 3; }; void g14(const R14 &) { }
template<class D14> struct B14{ static inline const R14 reg14{}; void f14() { g14(reg14); } };
int go14(){ B14<int> x14; int a14 = n14; x14.f14(); return n14 * 10 + a14; }
template <class T15> struct B15 { B15() { T15::nope15(); } }; struct X15 : B15<int> { }; int go15() { return 0; }
template <class T16> struct B16 { ~B16() { T16::nope16(); } }; struct X16 : B16<int> { }; int go16() { return 0; }
template <class T17> struct B17 { B17() { } B17(const B17 &) { T17::nope17(); } }; struct X17 : B17<int> { }; int go17() { X17 x17; return 0; }
template <class T18> struct B18 { B18() { } B18 &operator=(const B18 &) { T18::nope18(); return *this; } }; struct X18 { B18<int> b18; }; int go18() { X18 x18; return 0; }
template <class T19> struct B19 { B19() { T19::nope19(); } }; struct X19 { B19<int> b19; }; int go19() { return 0; }
template <class T20> struct B20 { B20() { T20::nope20(); } }; struct X20 { B20<int> b20; X20(int); }; int go20() { return 0; }
template <class T21> struct B21 { B21() { T21::nope21(); } }; struct X21 { B21<int> b21; X21() = default; }; int go21() { return 0; }
template <class T22> struct B22 { ~B22() { T22::nope22(); } }; struct X22 { B22<int> b22; ~X22() = default; }; int go22() { return 0; }
int n23 = 0; template <class T23> struct B23 { ~B23() { n23 += sizeof(T23); } }; struct X23 { B23<int> b23; }; struct Y23 : X23 { B23<char> c23; }; struct Z23 { Y23 y23[2]; ~Z23() = default; };
int go23() { { X23 x23; } int a23 = n23; { Y23 y23; } a23 = a23 * 10 + n23; { Z23 z23; } return a23 + n23; }
int n24 = 0; template <class T24> struct B24 { B24() { n24 += sizeof(T24); } ~B24() { n24 -= 1; } }; struct X24 { B24<int> b24; int k24 = 2; }; struct Y24 : X24 { B24<char> c24; Y24() = default; Y24(int) { } }; struct Z24 { Y24 y24[2]; ~Z24() = default; }; X24 g24; struct V24 : virtual X24 { }; struct P24 { X24 x24; virtual int f24() { return n24; } };
int go24() { int a24 = n24; { X24 x24; a24 += x24.k24; } X24 *p24 = new X24; delete p24; Y24 *q24 = new Y24[2]; delete[] q24; { Z24 z24; Y24 y24(3); } { V24 v24; P24 p24; a24 += p24.f24(); } static X24 s24; return a24 * 10 + n24; }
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
