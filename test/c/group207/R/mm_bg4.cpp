struct B { int b = 1; }; struct D : B { int d; };
struct P { int x; float f; };
int f(B &); int f(const B &);
int g(const B &); int h(B); int k(B &&); int l(const P &); int o(D); int q(const int &); int r(float);
struct M { int m(B &); int m(const B &); int n(B, int); };
struct K { K(const B &); K(int, B); };
void t(M m, double d, long i) {
  f({2.5});
  g({2.5});
  h({2.5});
  k({2.5});
  m.m({2.5});
  m.n({2.5}, 1);
  l({1, 2.5});
  l({2.5, 1});
  l({1, d});
  o({{2.5}, 1});
  o({{1}, 2.5});
  q({2.5});
  r({i});
  K a({2.5});
  K b(1, {2.5});
}
