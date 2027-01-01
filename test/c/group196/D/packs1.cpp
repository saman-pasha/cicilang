// a written pack outside an expansion
template <class... T> struct L {}; int g(...); template <class... T> int h(T...);
template <class... T> int a1(T... t) { return t; }
template <class... T> int a2(T... t) { g(t); g(t, t...); int x = t; if (t) return 1; T y; L<T> l; return 0; }
template <class... T> void a3(T t);
template <class... T> T a4(T... t);
template <int... N> int a5() { return N; }
template <class... T> int a6(T... t) { return h<T>(t...); }
template <class... T> struct S1 { T m; void f(T... t) { g(t); } int k = sizeof(T); };
template <class... T> struct S2 : T {};
template <class... T> int a7(T... t) { auto l = [=] { return t; }; return sizeof(t); }
template <class... T> int a8(T... t) { return (t + 1); }
template <class... T> using U = L<T>;
template <class... T> int a9(T... t) { while (t) ;
  for (auto x : { t }) ; return 0; }
template <class... T, class... U> int b1(U... u, T... t) { return g(t, u); }
template <class... T> int b2() { return T::v; }
struct M { template <class... T> int m(T... t) { return t; } template <class... T> M(T... t) { g(t); } };
