// an explicit argument of a pack that the call's argument does not begin with, or that no argument extends
template <class... T> struct V { V(int) {} V() {} }; template <class T> struct A { T t; };
template <class... T> int f(V<T...>) { return sizeof...(T); }
template <class... T> int pre(V<A<T>...>) { return sizeof...(T); }
struct S { template <class T, class U> int two(T *t, U u) { return 1; } template <int N> int m() { return N; } template <class T> int k() { return 1; } template <template <class> class Q> int q() { return 2; } };
int a() { return f<int>(3); }
int b() { return f<int>(V<int, char>()) +
  0; }
int b2() { return f<char>(V<int, char>()); }
int c() { return pre<long>(V<A<int>, A<char>>()); }
int d() { S s; return s.m<int>(); }
int e() { S s; return s.k<3>(); }
int g() { S s; return s.q<int>() + s.q<A>(); }
int h() { S s, *p = &s; return p->two<int>(3, 4) + s.two<int, char>(nullptr, 2); }
int h2() { S s, *p = &s; return p->two<int, int, int>(nullptr, 4); }
