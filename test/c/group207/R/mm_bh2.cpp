#include <cstdio>
struct C5 { operator const char *() const { return "q"; } operator bool() const { return true; } };
struct F { int w; F(int) : w(1) {} F(unsigned) : w(2) {} F(int (*)(int)) : w(4) {} };
struct G { int w; G(long) : w(1) {} G(const G &g) : w(g.w + 10) {} G(int) : w(2) {} };
struct H { operator G() const { return G(3); } };
struct D : G { D() : G(5L) {} };
struct Q { int w; Q(double) : w(1) {} Q(int &&) : w(2) {} Q(const char *) : w(3) {} };
int f(long &&) { return 1; } int f(const long &) { return 2; }
int main() { C5 c; H h; D d; int i = 1;
  F a(c); printf("%d %d\n", a.w, F(c).w);
  G g(1), g1(g), g2(h), g3(d), g4(2L); printf("%d %d %d %d %d\n", g.w, g1.w, g2.w, g3.w, g4.w);
  Q q(i), q1(1), q2(1.5f), q3("x"); printf("%d %d %d %d\n", q.w, q1.w, q2.w, q3.w);
  printf("%d %d\n", f(1), f(i)); }
