extern "C" int printf(const char *, ...);
template <int N1> int f1() { return f1<N1 - 1>(); }
template <> int f1<0>() = delete;
int go1() { return f1<15>(); }
template <int N2> struct A2 { static int f2() { return A2<N2 - 1>::f2(); } };
template <> struct A2<0> { static int g2(); };
int go2() { return A2<15>::f2(); }
template <class T3> struct A3 { T3 *p3 = 1.5; };
template <int N3> struct B3 { B3<N3 - 1> b3; };
template <> struct B3<0> { A3<int> a3; };
B3<12> x3;
int go3() { }
template <int N4> struct A4 { A4<N4 - 1> m4; };
template <> struct A4<0>;
A4<15> x4;
int go4() { }
template <int N5> struct A5 { A5<N5 - 1> m5; };
template <> struct A5<0>;
A5<9> x5;
A5<10> y5;
int go5() { }
int main() { return 0; }
