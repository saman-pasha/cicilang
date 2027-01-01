extern "C" int printf(const char *, ...);
template <class T1> int f1() { return T1::nope1(); }
template <class T1> int g1() { return T1::v1; }
template <class T1> int h1() { typename T1::t1 x1; return 0; }
template <class T1> int i1() { return sizeof(typename T1::t1); }
template <class T1> struct S1 { typename T1::t1 m1; };
template <class T1> int j1() { return T1::template q1<int>(); }
int go1() { return
  f1<int>() +
  g1<int *>() +
  h1<char>() +
  i1<int &>() +
  j1<int>(); }
S1<int> s1;
template <class T2> int f2(T2 t2) { return t2.nope2(); }
template <class T2> int g2(T2 t2) { return t2.v2; }
template <class T2> int h2(T2 t2) { return t2->v2; }
template <class T2> int i2(T2 t2) { return t2.T2::v2; }
struct A2 { int v2; };
int go2() { return
  f2(1) +
  g2(1) +
  h2(1) +
  g2(A2{2}); }
template <class T3> int g3() { return T3::v3; }
int go3() { return g3<int *>(); }
template <class T4> int i4() { return sizeof(typename T4::t4); }
int go4() { return i4<int &>(); }
template <class T5> int j5() { return T5::template q5<int>(); }
int go5() { return j5<int>(); }
template <class T6> int g6() { return T6::v6(1); }
int go6() { return g6<int *>(); }
template <class T7> int g7() { return sizeof(T7::v7); }
int go7() { return g7<int *>(); }
template <class T8> auto g8() { return &T8::v8; }
int go8() { return g8<int *>() == nullptr; }
template <class T9> int g9(T9 t9) { return t9.*(&T9::v9); }
int go9() { return g9(1); }
int main() { return 0; }
