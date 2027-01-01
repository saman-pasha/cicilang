#include <cstdio>
#include <cstdlib>
#include <vector.pl>
#include <cstring>
struct base { vector<int> v; void put(int x) { push(v, x); } int total() const { int t = 0; for (int x : v) t += x; return t; } };
struct derived : base { int twice() const { return 2 * total(); } };
struct holder { base b; int k; };
struct derived2 : holder { derived d; };
struct vb { vector<int> v; virtual int n() { return (int)len(v); } virtual ~vb() {} };
struct vd : vb { vector<int> w; int n() override { return (int)(len(v) + len(w)); } };
class bag {
  vector<int> items;
public:
  bag() = default;
  explicit bag(int x) { push(items, x); }
  bag(const bag &o) : items(clone(o.items)) {}
  bag &operator=(const bag &o) { if (this != &o) items = clone(o.items); return *this; }
  ~bag() {}
  bag &add(int x) { push(items, x); return *this; }
  size_t size() const { return len(items); }
};
struct q1 { vector<int> v; int k; q1() { k = 1; } };
struct q2 { vector<int> u; int k; q2() { k = 2; } };
struct hq { q1 a; q2 b; };
static bag twice(const bag &b) { bag r; for (size_t i = 0; i < 2 * b.size(); i++) r.add(2); return r; }
int main() {
  derived d; d.put(3); d.put(4); printf("%d\n", d.twice()); for (int i = 0; i < 4; i++) { char *raw = new char[sizeof(derived)]; memset(raw, 0x5a, sizeof(derived)); delete[] raw; } derived *p = new derived; p->put(1); printf("%d\n", p->total()); delete p;
  holder h; h.b.put(2); derived2 e; e.b.put(5); e.d.put(6); printf("%d %d %d\n", h.b.total(), e.b.total(), e.d.total()); derived a[2]; a[1].put(8); printf("%d\n", a[1].total());
  vd f; push(f.v, 1); push(f.w, 2); push(f.w, 3); vb *q = &f; printf("%d\n", q->n()); vb *g = new vd; printf("%d\n", g->n()); delete g;
  bag x; x.add(1); bag y = x; y.add(2); x = y; bag z = twice(x); bag two[2]; two[1].add(6); bag w(9); printf("%zu %zu %zu %zu %zu %zu\n", x.size(), y.size(), z.size(), two[0].size(), two[1].size(), w.size());
  hq m; push(m.a.v, 7); push(m.b.u, 8); printf("%d %d %zu %zu\n", m.a.k, m.b.k, len(m.a.v), len(m.b.u));
  return 0;
}
