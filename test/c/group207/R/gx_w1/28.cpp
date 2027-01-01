struct P { signed char a; int b; unsigned char c = 3; }; struct N { P p; float f; };
int f(P p) { return p.a + p.b + p.c; }
int main() {
  const int k = 300; int n = 5; double d = 2.5;
  P r = P(301, 2);
  P s(k, n, n);
  P t(n, d);
  N m(P(1, 2), 16777217);
  static P st(302, 3.5);
  P *h = new P(302, 2.5);
  f(P(303, 1));
  P q{301, 2};
  f(P{303, 1});
  P *g = new P{302, 2};
  delete h; delete g;
}
