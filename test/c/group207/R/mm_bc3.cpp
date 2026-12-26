struct S { int a; S() : a(0) {} S(int x) : a(x) {} };
struct B { int b; B(int, int, int); };
struct K1 { K1(int *); K1(B &); K1(S &); K1(unsigned); };
struct K2 { template <class T> K2(T *); K2(B &); K2(S); K2(int, int); };
struct M { void g(B &); void g(S &); void g(unsigned); };
void f(B &); void f(const S &); void f(unsigned);
void t() {
  K1({1, 2});
  K2 k({1, 2});
  M m; m.g({1, 2});
  f({1, 2});
}
