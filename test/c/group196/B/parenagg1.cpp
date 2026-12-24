// C++20's parenthesized aggregate: each item's conversion words, and no narrowing (1.6.196; [dcl.init.general]/16.6.2.2)
#include <cstdio>
struct P { signed char a; int b; unsigned char c = 3; };
struct N { P p; float f; };
struct D : P { int d; };
union U { int i; float f; };
P g(300, 1.5);
P ga[2] = { { 1, 2 }, { 45, 2 } };
int arr[](1.5, 2);
static P gs(1, 2.5, 'c');
int f(P p) { return p.a + p.b + p.c; }
int main() {
  const int k = 300; int n = 5; double d = 2.5;
  P p(300, 1);
  P q(1, 1.5);
  P r = P(301, 2);
  P s(k, n, n);
  P t(n, d);
  N m(P(1, 2), 16777217);
  U u(1.5);
  static P st(302, 3.5);
  int a[2](1.5, 'a');
  P *h = new P(302, 2.5);
  D dd({ 1, 2 }, 3.5);
  std::printf("%d %d %d %d %d %d %g %d %d %d %d %d\n", f(p), f(q), f(r), f(s), f(t), f(m.p), m.f, u.i, f(st), a[0] + a[1], f(*h), dd.d + dd.a);
  std::printf("%d %d %d %d\n", f(g), f(ga[1]), arr[0] + arr[1], f(gs));
  delete h;
  return f(P(303, 1));
}
