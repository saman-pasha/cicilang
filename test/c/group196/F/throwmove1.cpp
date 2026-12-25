extern "C" int printf(const char *, ...);
struct M { int v; M(int x) : v(x) { } M(const M &o) : v(o.v) { printf("copy\n"); } M(M &&o) : v(o.v) { o.v = 0; printf("move\n"); } ~M() { printf("~%d\n", v); } };
void f(M m) { throw m; }
void g() { M m(2); throw m; }
void h() { M m(3); try { throw m; } catch (M &x) { printf("h %d %d\n", x.v, m.v); } }
void i() { try { M m(4); throw m; } catch (M &x) { printf("i %d\n", x.v); } }
void j(M &m) { throw m; }
void k() { static M m(6); throw m; }
void l() { const M m(7); throw m; }
void n(M &&m) { throw m; }
void o() { M m(9); throw (m); }
void p() { M m(10); auto q = [m]() mutable { throw m; }; q(); }
void r(int c) { M m(11); if (c) { { throw m; } } }
struct N { M a; int k; };
void s() { N m{M(12), 1}; throw m; }
int main() {
  void (*fs[])() = {g, h, i, k, l, o, p, s};
  for (auto x : fs) { try { x(); } catch (M &e) { printf("got %d\n", e.v); } catch (N &e) { printf("N %d\n", e.a.v); } }
  try { f(M(1)); } catch (M &e) { printf("got %d\n", e.v); }
  try { M z(5); j(z); } catch (M &e) { printf("got %d\n", e.v); }
  try { n(M(8)); } catch (M &e) { printf("got %d\n", e.v); }
  try { r(1); } catch (M &e) { printf("got %d\n", e.v); }
}
