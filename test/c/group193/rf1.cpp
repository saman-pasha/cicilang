extern "C" int printf(const char *, ...);
int a[3] = {1, 2, 3}; double d[2] = {1.5, 2.5}; int n;
int (&g(int))[3] { n++; return a; } double (&g(char))[2] { return d; }
struct S { int v[2] = {4, 5}; int (&get(int))[2] { return v; } int (&get(char))[2] { return v; } int (&operator()())[2] { return v; } int (&operator[](int))[2] { return v; } };
namespace q { int b[2] = {8, 9}; int (&g(int))[2] { return b; } int s() { int t = 0; for (int x : g(1)) t += x; for (int x : ::g(1)) t += x; return t; } }
int one(int (&g)[3]) { int t = 0; for (int x : g) t += x; return t; }
int main() {
  int s = 0; for (int x : g(1)) s += x; for (double x : g('c')) s += (int)(x * 10); printf("%d %d\n", s, n); s = 0;
  for (int &x : g(1)) x *= 2; for (auto &x : g(2)) { x++; s += x; } for (const auto &x : g('c')) s += x; printf("%d %d %d\n", s, a[0], n);
  S o; for (int x : o.get(1)) s += x; for (int x : o.get('a')) s += x; for (int x : o()) s += x; for (int x : o[3]) s += x; printf("%d\n", s);
  for (int x : (g(1))) s += x; for (auto x : a) for (auto y : g('c')) s += x * y; printf("%d %d %d\n", s, q::s(), one(a));
  int (&r)[3] = g(1); for (int x : r) s += x; for (auto &&x : g(1)) s += x; for (int x : g(1)) { if (x == 5) continue; if (x == 7) break; s += x; } printf("%d %d\n", s, n);
}
int i4 = 4; double e4 = 2.5; int &h(int) { return i4; } double &h(char) { return e4; }
int refs() { double &z = h('c'); auto &w = h('c'); auto &y = g('c'); double (&r)[2] = g('c'); int &q = h(3); z += 1; q++; printf("%g %g %g %g %d %d\n", z, w, y[1], r[0], i4, 1); return 0; }
static int rr = refs();
