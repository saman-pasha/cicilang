struct S { int a; S() : a(0) {} S(int x) : a(x) {} };
struct P { int x, y; };
struct M { static int k(S &); int l(S &); int m(S); int n(int &); int o(int); int p(P &); int q(const P &); int r(S, int); int s(const S &); int t(S &&cx); int u(P); int v(P &&ab); };
void t() {
  int i = 0; M m;
  M::k({});
  M::k({1});
  M::k({1, 2});
  m.l({});
  m.l({1, 2});
  m.m({1, 2});
  m.n({1});
  m.n({});
  m.o({1, 2});
  m.o({&i});
  m.p({1, 2});
  m.q({1, 2, 3});
  m.r({1, 2}, 3);
  m.s({1, 2});
  m.t({1, 2});
  m.u({1, 2, 3}); m.v({1, 2, 3});
}
