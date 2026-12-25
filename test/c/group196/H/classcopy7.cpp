// an aggregate class that is a member (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n;  void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static int byval(Bag b) { b.add(100); return b.sum(); }
static Bag same(const Bag &b) { return b; }
struct Two { Bag x; Bag y; int k; Two(const Bag &a) : x(a), y(a), k(1) { y.add(7); } };
int main() {
  Bag a = {}; a.add(1); a.add(2);
  Bag b = a; b.add(3); Bag c(b); c.add(4);
  std::printf("%d %d %d\n", a.sum(), b.sum(), c.sum());
  std::printf("%d %d\n", byval(a), a.sum());
  Bag d = same(c); d.add(5); std::printf("%d %d\n", c.sum(), d.sum());
  a = d; a.add(6); std::printf("%d %d %d\n", a.sum(), d.sum(), a.n);
  Two t(a); Two u = t; u.x.add(1000); std::printf("%d %d %d %d\n", t.x.sum(), t.y.sum(), u.x.sum(), u.y.sum());
  Bag *p = new Bag(a); p->add(1); std::printf("%d %d\n", p->sum(), a.sum()); delete p;
  a = *&a; std::printf("%d\n", a.sum());
  return 0;
}
