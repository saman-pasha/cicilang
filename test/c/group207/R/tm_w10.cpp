extern "C" int printf(const char *, ...);
template <class T1> struct B1 { B1() { T1::nope1(); } };
struct X1 : B1<int> { };
int go1() { X1 x1;
  X1 y1;
  return 0; }
template <class T2> struct B2 { B2() { T2::nope2(); } };
struct X2 { B2<int> b2; };
struct Y2 : X2 { };
Y2 g2;
int go2() { return 0; }
template <class T3> struct B3 { B3() { T3::nope3(); } };
struct X3 { B3<int> b3; X3() = default; };
X3 f3() { return X3(); }
int go3() { return 0; }
template <class T4> struct B4 { ~B4() { T4::nope4(); } };
struct X4 { B4<int> b4; };
int go4() { X4 x4; return 0; }
template <class T5> struct B5 { ~B5() { T5::nope5(); } };
struct X5 { B5<int> b5; ~X5() = default; };
int go5() { X5 x5; return 0; }
template <class T6> struct B6 { B6(int); };
struct X6 { B6<int> b6; };
struct Y6 : B6<char> { };
int go6() { X6 x6;
  Y6 y6;
  return 0; }
struct U7{ int n7; int a7; int f7(); }; typedef int U7::*PM7; typedef int (U7::*PF7)(); 
void g7(PM7 &); void h7(const PM7 &); void k7(PF7 &); void m7(int U7::*&&);
int go7() { const PM7 z7 = &U7::n7; const PF7 y7 = &U7::f7; int U7::*const x7 = z7;
 z7 = &U7::a7;
 y7 = nullptr;
 x7 = z7;
 g7(&U7::n7);
 g7(z7);
 h7(z7);
 k7(y7);
 m7(z7);
 PM7 &r7 = z7;
 int U7::*w7 = z7;
 char q7 = z7;
 PM7 v7 = 1; }
struct Acc8 { int t8{}; void go8(){ auto a8=[this]()->Acc8&{ return *this; }; a8().t8++; } void h8() const { auto a8=[this]()->Acc8&{ return *this; }; } };
struct B8 { }; struct C8 { void go8() { auto b8 = [this]() -> B8 & { return *this; }; } };
int go8(){ Acc8 k8; k8.go8(); }
int main() { return 0; }
