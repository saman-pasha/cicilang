// a move, declarators in one declaration, an empty list, an array of such objects (1.6.214)
#include <cstdio>
#include <utility>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag make(int k) { Bag b; b.n = 0; b.add(k); return b; }
int main() {
  Bag a; a.n = 0; a.add(1); a.add(2);
  Bag b = std::move(a); std::printf("%d\n", b.sum());
  Bag c = make(4), d = c; d.add(1); std::printf("%d %d\n", c.sum(), d.sum());
  Bag e = {}; e.add(3); std::printf("%d %d\n", e.sum(), e.n);
  Bag z[2] = { c, d }; std::printf("%d %d\n", z[0].sum(), z[1].sum());
  return 0;
}
