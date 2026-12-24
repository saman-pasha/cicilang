// the object that a call's reference names is the object, not a copy whose bytes are dropped again: a function's, a member function's, a namespace's, a template's (1.6.214)
#include <string.pl>
#include <vector.pl>
#include <stdio.h>
struct cnt { int k; vector<int> v; };
static vector<int> row(int a, int b) { vector<int> v; push(v, a); push(v, b); return v; }
static cnt mc(int k) { return {k, row(k, 2)}; }
static const cnt &same(const cnt &t) { return t; }
static vector<int> &vec(cnt &t) { return t.v; }
struct hol { cnt c; cnt &get() { return c; } const cnt &cget() const { return c; } cnt make() const { return mc(c.k + 1); } static cnt &glob() { static cnt g = mc(40); return g; } };
struct nest { cnt a; string s; };
static int nst(const nest &n) { return n.a.k + (int)len(n.s); }
namespace n { cnt &pick(cnt &a, cnt &b) { return a.k > b.k ? a : b; } }
template<class T> T &tref(T &t) { return t; }
int main() { cnt u = mc(5), w = mc(6);
  printf("%d %d\n", same(u).v[0], (int)len(same(u).v)); const cnt &r = same(u); const auto &s = same(u); auto &&t = same(u); printf("%d %d %d\n", r.k, s.v[1], t.v[0]);
  printf("%d\n", vec(u)[0]); push(vec(u), 7); const vector<int> &q = vec(u); const auto &x = vec(u); auto &&y = vec(u); push(y, 8); printf("%d %d %d\n", (int)len(q), (int)len(x), (int)len(u.v));
  hol o; o.c = mc(9); push(o.get().v, 3); printf("%d %d %d\n", (int)len(o.cget().v), o.make().v[0], hol::glob().v[0]); const cnt &g = o.get(); const cnt &m = o.make(); const auto &m2 = o.make(); printf("%d %d %d\n", g.v[0], m.v[0], m2.v[1]);
  push(n::pick(u, w).v, 11); printf("%d %d\n", (int)len(w.v), same(n::pick(u, w)).v[2]); const cnt &np = n::pick(u, w); printf("%d\n", np.k); printf("%d\n", tref(u).v[0]); const cnt &tr = tref(w); printf("%d\n", tr.v[0]);
  const cnt &cc = u.k > 9 ? u : w; printf("%d\n", cc.k); const cnt &cd = u.k > 9 ? mc(1) : mc(2); printf("%d\n", cd.v[0]); hol *p = &o; printf("%d\n", p->cget().v[0]); const cnt &pc = p->cget(); printf("%d\n", pc.v[0]);
  printf("%d %d\n", nst({{4, row(1, 2)}, "text"}), nst(nest{mc(5), "a longer text of the heap"})); return 0; }
