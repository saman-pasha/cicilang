extern "C" int printf(const char *, ...);
struct C { double v; C(double x) : v(x) {} C(const C &o) : v(o.v) {} ~C() { v = -1; } };
C g(4);
C &oc(int) { return g; } C oc(double x) { return C(x); }
C od(double x) { return C(x); } C &od(int) { return g; }
template <class T> T &fwd(C &c) { return c; }
int main() {
  double &a = oc(1).v; a += 1; double &&b = oc(1.5).v; b += 1; double &c = od(1).v; c += 1; double &&d = od(2.5).v; d += 1; double &e = fwd<C>(g).v; e += 1;
  printf("%g %g %g\n", g.v, b, d);
  return 0; }
