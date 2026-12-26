// braced arguments that nothing takes or that two take alike
struct S { int a; S() : a(0) {} S(int x) : a(x) {} };
struct P { int x, y; };
struct B { int b; B(int, int, int); };
int f1(S &, const int &);
template <class U> int f1(const S &, U &&);
int f1(int, int &&);
struct K1 { template <class T> K1(T *); K1(B &); K1(S &); K1(unsigned); };
struct K2 { K2(int, S); K2(long, S); };
struct K3 { K3(int, long); template <class T> K3(S, T); };
struct K4 { K4(S, long); template <class T> K4(S, T); K4(int, long); };
struct M { int g(S, int); template <class T> int g(int, T); };
void t() {
  M m;
  f1({1}, true);
  K1({1, 2});
  K2 k({}, 1);
  K2 k1({1}, {1, 2});
  K3 k3({}, 1);
  K4({}, 'c');
  m.g({}, 1);
  m.g({}, 1L);
}
