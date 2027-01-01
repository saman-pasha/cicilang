// a move leaves the source empty; an assignment of a call's value, of a moved object, of the object itself (1.6.214)
#include <cstdio>
#include <utility>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag() : n(0) {} void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag make(int k) { Bag b; b.add(k); return b; }
int main() {
  Bag a; a.add(1); a = make(5); std::printf("%d %d\n", a.sum(), a.n); Bag b; b.add(2); b.add(3); a = std::move(b); std::printf("%d %d %d\n", a.sum(), a.n, b.sum());
  b = a; b.add(1); a = a; a = std::move(a); std::printf("%d %d\n", a.sum(), b.sum()); Bag c(std::move(b)); std::printf("%d\n", c.sum());
  return 0;
}
