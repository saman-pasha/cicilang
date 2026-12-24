#include <cstddef>
typedef unsigned char u8;
struct S { int a; short h; float f; int get() const { return a; } void set(short v) { h = v; } unsigned long size() const { return 1; } };
char r1(int i) { return i; }
unsigned r2(int i) { return i; }
float r3(double d) { return d; }
void take(char c, unsigned u, float f);
int g(S &s, int i, unsigned u, long l, double d, float f, char c, u8 uc, const int &r) {
  s.h = i; s.f = d; s.a = u; s.set(i);
  short x = l; int k = s.size(); char q = r; int z = d; z += d; c += i; f = f * 2.0;
  take(i, i, d);
  bool b = i; b = d; if (d) i = 1; if (f) i = 2; b = !f; b = f && d;
  int a[2] = {k, x}; a[0] = l; for (int j = 0; j < s.size(); ++j) a[1] += j;
  auto lam = [&](int p) -> char { return p; }; lam(l);
  uc = c; c = uc; u = i; i = u; l = u + i; u = -1; d = l; f = i;
  int y(l); int w = static_cast<int>(l); int v = (int)d; int t = int(l);
  static int st = l; const int cn = l; i = s.get() * l; delete new int(l);
  return l + z + b + y + w + v + t + st + cn + q;
}
struct T { char c; unsigned u; T(int i, long l) : c(i), u(l) {} T() : c(0), u(0) {} int m() { c = u; return u; } };
template <class X> X tw(int i, long l) { X x = i; x = l; return x; }
int h() { return tw<char>(1, 2) + tw<int>(1, 2l); }
