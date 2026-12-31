#include <compare>
extern "C" int printf(const char *, ...);
struct X1{int v1;}; int f1(X1&&){return 1;} int f1(const X1&&){return 2;} const X1 cmk1(){return {2};} X1 mk1() { return {3}; }
int go1(){ const X1 c1{4}; X1 d1{5}; return f1(cmk1()) + f1(mk1()) * 10 + f1(static_cast<const X1 &&>(c1)) * 100 + (f1(static_cast<X1 &&>(d1)) - 1); }
struct X2{int v2; X2(int a2) : v2(a2) {} ~X2() {} }; int f2(X2&&){return 1;} int f2(const X2&){return 2;} const X2 cmk2(){return {2};} X2 mk2() { return {3}; }
int go2(){ return f2(cmk2()) + f2(mk2()) * 10; }
struct B3 { int z3; }; struct X3 : B3 {int v3; }; int f3(B3&&){return 1;} int f3(const B3&){return 2;} const X3 cmk3(){return {{2}, 3};} X3 mk3() { return {{3}, 4}; }
int go3(){ return f3(cmk3()) + f3(mk3()) * 10; }
struct X4{int v4; int g4() && { return 1; } int g4() const && { return 2; } int g4() & { return 3; } }; const X4 cmk4(){return {2};} X4 mk4() { return {3}; }
int go4(){ X4 d4{1}; return cmk4().g4() + mk4().g4() * 10 + d4.g4() * 100; }
struct O5{int s5=0; O5&operator<<(int x5){s5+=x5;return *this;}}; struct In5{ operator int()const{return 5;} }; O5&operator<<(O5&o5,In5){o5.s5=100;return o5;}
int go5(){ O5 o5; In5 i5; o5<<i5; return o5.s5; }
struct O6{int s6=0; O6&operator<<(int x6){s6+=x6;return *this;}}; struct In6{ operator int()const{return 5;} friend O6&operator<<(O6&o6,const In6 &){o6.s6=100;return o6;} };
int go6(){ O6 o6; In6 i6; o6<<i6; return o6.s6; }
struct O7{int s7=0; O7&operator<<(int x7){s7+=x7;return *this;}}; struct In7{ int k7; operator int()const{return 5;} }; O7&operator<<(O7&o7,In7){o7.s7=100;return o7;}
int go7(){ O7 o7; o7<<In7{3}; o7 << 7; return o7.s7; }
enum class Sz8{s8,m8}; constexpr bool operator==(Sz8 a8,int b8){return (int)a8==b8;}
int go8(){ Sz8 k8 = Sz8::s8; return (1==Sz8::m8) + (Sz8::m8 != 1) * 2 + (0 != Sz8::m8) * 4 + (0 == k8) * 8; }
enum class Sz9{s9,m9}; constexpr auto operator<=>(Sz9 a9,int b9){return (int)a9<=>b9;}
int go9(){ Sz9 k9 = Sz9::s9; return (Sz9::m9<2) + (2 > Sz9::m9) * 2 + (0 >= k9) * 4 + (k9 <= 5) * 8 + (5 < k9) * 16; }
enum class E10{a10,b10}; bool operator==(E10,E10){return true;}
int go10(){ return (E10::a10 != E10::b10) + (E10::a10 == E10::b10) * 2; }
enum E11{a11,b11}; bool operator==(E11,E11){return true;}
int go11(){ E11 x11 = a11, y11 = b11; return (x11 != y11) + (x11 == y11) * 2; }
enum E12{a12,b12}; auto operator<=>(E12, E12){return 1 <=> 0;}
int go12(){ E12 x12 = a12, y12 = b12; return (x12 < y12) + (x12 > y12) * 2; }
enum E13{a13,b13}; struct K13 { int z13; }; bool operator==(E13,K13){return true;}
int go13(){ E13 x13 = a13; K13 k13{0}; return (x13 == k13) + (k13 == x13) * 2 + (k13 != x13) * 4 + (a13 == k13) * 8; }
struct T14{ int c14=0; T14&operator,(int v14){c14+=v14;return *this;} T14&g14(int v14){return *this,v14;} T14 &h14(int v14) { return (*this, v14), 2; } };
int go14(){ T14 t14; t14.g14(3); T14 &r14 = (t14, 5); t14.h14(6); return t14.c14; }
struct T15{ int c15=0; T15 &operator+(int v15){c15+=v15;return *this;} T15&g15(int v15){return *this + v15;} T15 &operator!() { c15++; return *this; } T15 &n15() { return !*this; } T15 &operator&() { return *this; } T15 &m15() { return &*this; } bool operator<(T15 &) { return true; } };
int go15(){ T15 t15; t15.g15(3); T15 &r15 = t15 + 5; t15.n15(); T15 &q15 = !t15; T15 &s15 = t15.m15(); return t15.c15; }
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
}
