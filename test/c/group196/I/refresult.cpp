// a reference result that names an object which owns, a global handed to a reference, a range-based for over a const range (1.6.214)
#include <vector.pl>
extern "C" int printf(const char *, ...);
struct bag { vector<int> v; vector<int> *p() { return &v; } vector<int> &get() { return v; } bag &self() { return *this; } }; bag g; vector<int> &gv() { return g.v; } bag &gb() { return g; } vector<int> &pick(vector<int> &a, vector<int> &b, int k) { return k ? a : b; }
int np9(); int ng2(); namespace nr { vector<int> w; vector<int> &gv() { return w; } } namespace nq { vector<double> w; vector<double> gv() { vector<double> v; push(v, 1.5); return v; } }
int main() { np9(); ng2(); push(nr::gv(), 3); push(nr::gv(), 4); printf("%d %g\n", (int)len(nr::w), nq::gv()[0]); push(*g.p(), 3); push(gv(), 4); push(g.get(), 5); push(g.self().v, 6); push(gb().v, 7); push(gb().get(), 8); vector<int> a, b; push(pick(a, b, 1), 1); push(pick(a, b, 0), 2); push(pick(a, b, 0), 3);
  gv()[0] = 9; int n = 0; for (int x : gv()) n += x; for (int x : g.get()) n += x; vector<int> &r = gv(); push(r, 1); vector<int> c = clone(gv()); clear(gv()); a = clone(pick(a, b, 0)); printf("%d %d %d %d %d %d\n", (int)len(gv()), (int)len(a), (int)len(b), n, (int)len(c), gv() == c); return 0; }
#include <string.pl>
#include <map.pl>
struct B { vector<int> v; vector<string> s; map<int, double> m; void fill() { push(v, 1); push(v, 2); push(s, string("ab")); m[3] = 1.5; m[1] = 2.5; }
  int sum() const { int t = 0; for (int x : v) t += x; for (auto &x : v) t += x; for (const auto &w : s) t += (int)len(w); for (auto &w : s) t += (int)len(w); return t; }
  void twice() { for (auto &x : v) x *= 2; } };
double all(const map<int, double> &m) { double t = 0; for (auto &[k, x] : m) t += k * x; for (const auto &[k, x] : m) t += x; return t; }
int np9() { B b; b.fill(); b.twice(); printf("%d %g\n", b.sum(), all(b.m)); const B &c = b; for (int x : c.v) printf("%d\n", x); const vector<int> k = [int; 5, 6]; for (auto x : k) printf("%d\n", x); return 0; }
struct H2 { vector<int> v; int k; }; void add(H2 &h, int x) { push(h.v, x); h.k++; } H2 g2;
int ng2() { add(g2, 1); printf("%d\n", (int)len(g2.v)); return 0; }
