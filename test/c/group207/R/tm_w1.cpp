extern "C" int printf(const char *, ...);
template <int N1> struct A1 { A1<N1 - 1> m1; };
template <> struct A1<0>;
A1<2> x1;
int go1() { }
template <class T2> struct B2 { int v2; };
template <> struct B2<int>;
B2<int> *p2;
B2<char> c2;
B2<int> d2;
int f2(B2<int> k2) { return 0; }
int go2() { return sizeof(B2<int>) + p2->v2 + c2.v2; }
template <class T3> struct B3 { int v3; static int k3; };
template <class T3> struct B3<T3 *>;
B3<int *> d3;
int go3() { B3<char *> e3; return B3<int *>::k3 + B3<int *>::s3(); }
template <class T4> struct B4 { int v4; };
template <> struct B4<int>;
struct D4 : B4<int> { };
int go4() { new B4<int>; return 0; }
int main() { return 0; }
