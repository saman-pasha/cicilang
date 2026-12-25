// an instance's members and bases of types that make none: each at the member's line, with what asked the instance (1.6.214)
struct S { int a; }; struct I;
template<class T> struct TF;
template<class T> struct A1 { T a; };
template<class T> struct A2 { T *a; T &b; T c[2]; };
template<class T> struct A3 { TF<T> m;
  int k; };
template<class T> struct A4 : T { };
template<class T> struct A5 { A1<T> m; };
template<class T, int N> struct A6 { T a[N]; };
template<class T> struct A7 { T f(T); };
A1<void> v1;
A2<void> v2;
A3<int> v3;
A4<int> v4;
A5<void> v5;
A6<int, -1> v6;
A7<void> v7;
A1<I> v8;
int f() { A1<int()> a; return 0; }
A4<I> v9;
template<class T> struct A8 { enum { E = T::v }; int k[T::v]; };
A8<S> va;
template<class T> struct A9 { static const int q = T::v; typedef typename T::u U; int nosuch2 = T::w; };
A9<S> vb;
A9<S> *vc;
int g() { return vb.nosuch2; }
