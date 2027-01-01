extern "C" int printf(const char *, ...);
template <class T1> struct P1 { static int s1; static const int k1 = 1; }; template <> struct P1<void> { static int s1; static const int k1 = 3; };
template <class T1> int P1<T1>::s1 = 7;
int P1<void>::s1 = 8;
const int P1<void>::k1 = 4;
int P1<void>::s1 = 9;
int go1() { return P1<void>::s1; }
template <class T2> struct Pr2 { T2 t2; Pr2(); int f2(); int g2(); };
template <> struct Pr2<void> { int k2; Pr2(); int f2(); };
template <class T2> Pr2<T2>::Pr2() : t2(5) { } template <class T2> int Pr2<T2>::f2() { return 2; } template <class T2> int Pr2<T2>::g2() { return 2; }
int Pr2<void>::g2() { return 1; }
template <> int Pr2<void>::f2() { return 1; }
int go2() { Pr2<int> p2; return p2.f2(); }
template <class T3> struct Q3 { int f3(); int g3(); }; template <class T3> struct Q3<T3 *> { int f3(); };
template <class T3> int Q3<T3>::f3() { return 1; } template <class T3> int Q3<T3>::g3() { return 1; } template <class T3> int Q3<T3 *>::f3() { return 2; }
int go3() { Q3<int *> q3; return q3.f3() + q3.g3(); }
template <class T4> struct Q4 { int a4; int f4(); }; template <class T4> struct Q4<T4 *> { int v4; int f4(); }; template <> struct Q4<char> { int w4; int f4(); };
template <class T4> int Q4<T4>::f4() { return v4; }
template <class T4> int Q4<T4 *>::f4() { return nope4; }
int Q4<char>::f4() { return a4; }
int go4() { Q4<char> c4; return c4.f4(); }
int main() { return 0; }
