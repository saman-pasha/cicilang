// an aggregate class from a call of a reference, in a member, in a for's declaration (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag g0;
static Bag &ref() { return g0; }
static const Bag &cref() { return g0; }
struct Box { Bag in; int k; const Bag &get() const { return in; } };

int main() {
  g0.add(1); g0.add(2);
  Bag a = ref(); a.add(3); auto b = cref(); b.add(4); Bag c{ref()}; c.add(5); std::printf("%d %d %d %d\n", g0.sum(), a.sum(), b.sum(), c.sum());
  Box x = { a, 7 }; Box y = x; y.in.add(1); std::printf("%d %d %d\n", x.in.sum(), y.in.sum(), y.k);
  Bag d = y.get(); Bag e = y.in; d.add(10); std::printf("%d %d %d\n", d.sum(), e.sum(), 0);
  Box z = {}; z = y; std::printf("%d %d\n", z.in.sum(), z.k); const Bag f = z.in; std::printf("%d\n", f.sum());
  
  for (Bag q = a; q.n < 5; q.add(1)) std::printf("%d ", q.sum()); std::puts("");
  return 0;
}
