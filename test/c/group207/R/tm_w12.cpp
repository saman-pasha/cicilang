extern "C" int printf(const char *, ...);
template <class T1> struct B1 { B1() { T1::nope1(); } };
int go1() { B1<int> b1;
  return 0; }
template <class T2> struct B2 { int f2() { return T2::nope2(); } int g2() { return T2::v2; } };
int go2() { B2<int> b2;
  return b2.f2() +
   b2.g2(); }
template <class T3> struct B3 { ~B3() { T3::nope3(); } };
B3<int> b3;
int go3() { 
  return 0; }
int main() { return 0; }
