extern "C" int printf(const char *, ...);
struct X1{int v1;}; int f1(X1&&); const X1 cmk1(); int go1() { f1(cmk1()); X1 &&r1 = cmk1(); }
struct X2{int v2; X2(int); X2(const X2 &); }; const X2 cmk2(); int go2() { X2 &&r2 = cmk2(); const X2 c2(1); X2 &&q2 = static_cast<const X2 &&>(c2); const X2 &&s2 = cmk2(); X2 t2 = cmk2(); }
struct B3 { }; struct X3 : B3 {int v3; }; const X3 cmk3(); int go3() { B3 &&r3 = cmk3(); const B3 &&q3 = cmk3(); const int ci3(); int &&z3 = ci3(); }
template<class T4> struct S4{ T4 v4; S4(T4 x4):v4(x4){} template<class U4> explicit S4(S4<U4> o4):v4((T4)o4.v4){} };
int g4(S4<short>);
int go4(){ S4<int> x4(3); return g4(x4); }
struct Ex5{int k5; explicit Ex5(int x5):k5(x5){}};
template<class T5> struct O5{
  T5 v5{};
  O5()=default;
  O5(int t5):v5(t5){} };
int go5(){
  O5<Ex5> e5(5);
  O5<Ex5> f5;
  return e5.v5.k5; }
struct Ex6{int k6; explicit Ex6(int x6):k6(x6){}};
template<class T6> struct O6{
  T6 v6 = T6();
  O6()=default;
  O6(int t6):v6(t6){} };
template <class T6> struct P6 : O6<T6> { P6() = default; };
int go6(){
  P6<Ex6> f6;
  return f6.v6.k6; }
int main() { return 0; }
