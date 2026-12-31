#include <initializer_list>
extern "C" int printf(const char *, ...);
struct S1{int v1;}; int operator+(S1 a1,auto b1){return a1.v1+b1;} template <class T1> int operator-(S1 a1, T1 t1) { return a1.v1 - t1; } auto operator*(const auto &a1, S1 b1) { return S1{(int)a1 * b1.v1}; }
int go1(){ S1 s1{3}; return s1+4 + (s1 + 'a' - 97) + (s1 - 1) * 10 + (2 * s1).v1 * 100 - 500; }
struct S2{int v2; int operator+(auto b2) { return v2 + b2; } friend int operator-(S2 a2, auto b2) { return a2.v2 - b2; } }; template <class T2> struct Q2 { T2 t2; }; int operator+(Q2<int> a2, auto b2) { return a2.t2 * b2; }
int go2(){ S2 s2{3}; Q2<int> q2{4}; return s2+4 + (s2 - 1) * 10 + (q2 + 5); }
struct A3{ int s3; A3(std::initializer_list<int> l3,int k3=0):s3(k3){for(int i3:l3)s3+=i3;} }; int f3(A3 a3) { return a3.s3; } A3 g3() { return {{1, 2}, 5}; }
int go3(){ A3 e3{{1,2},7}; A3 h3 = {{3, 4}, 1}; A3 i3{5, 6}; return e3.s3 + h3.s3 * 10 + i3.s3 + f3({{1, 1}, 2}) + g3().s3; }
struct P4{ int n4; P4(std::initializer_list<int> l4={}):n4((int)l4.size()){} };
int go4(){ P4 q4{1,2}; P4 r4; P4 s4{}; P4 t4{1, 2, 3}; return q4.n4 + r4.n4 * 10 + s4.n4 * 20 + t4.n4 * 30; }
struct M5{ int n5; M5(std::initializer_list<std::initializer_list<int>> l5){n5=(int)l5.size() * 10; for (auto &i5 : l5) n5 += i5.size(); } };
int go5(){ M5 a5{{1,2,3},{4}}; M5 b5 = {{1}, {2, 3}, {4, 5, 6, 7}}; return a5.n5 + b5.n5; }
struct A6{ int s6; A6(std::initializer_list<int> l6,int k6):s6(k6){for(int i6:l6)s6+=i6;} A6(int a6, int b6) : s6(a6 * b6) {} };
int go6(){ A6 e6{{1,2},7}; A6 h6{3, 4}; return e6.s6 + h6.s6; }
struct T7{ operator auto()const{return 2.5;} };
int go7(){ T7 t7; double d7=t7; return (int)(d7*2); }
struct T8{ operator decltype(nullptr)()const{return nullptr;} };
int go8(){ T8 t8; int*p8=t8; return p8==nullptr; }
struct A9 { int n9 = 3; operator auto() const { return n9 + 1; } }; template <class T9> struct B9 { T9 t9; operator auto() const { return t9; } operator double() const { return 9; } };
int go9() { A9 a9; int k9 = a9; B9<int> b9{5}; int j9 = b9; double d9 = b9; return k9 * 10 + j9 + (int)d9 * 100 - 800; }
struct A10{int v10; operator bool(this const A10&a10){return a10.v10>0;} operator int(this A10 a10) { return a10.v10; } };
int go10(){ A10 a10{3}; int k10 = a10; return (a10?1:2) + k10 * 10; }
struct A11 { int n11 = 3; operator auto *() { return &n11; } operator const auto &() const { return n11; } };
int go11() { A11 a11; int *p11 = a11; *p11 = 7; const A11 b11; const int &r11 = b11; return a11.n11 * 10 + r11; }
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
}
