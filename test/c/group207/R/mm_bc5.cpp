// templates over braced lists: each one's reason
struct S { int a; S() : a(0) {} S(int x) : a(x) {} };
struct K1 { template <class T> K1(T *); K1(S &); K1(unsigned); };
struct K2 { template <class T, class U> K2(T, const U &); K2(S &, int); };
struct M { template <class T> int g(T &&); int g(S &); template <class T> static int h(T, T); };
template <class T> void f(T); void f(int *, int);
template <class T, class U> void g(const T &, U *);
void t() {
  int i = 0; M m;
  K1({1, 2});
  K2 k({1}, 2);
  K2 l({}, "x");
  m.g({1, 2});
  M::h({1}, {2});
  f({1});
  g({1}, &i);
  g({1}, i);
}
