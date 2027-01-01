// an aggregate class: a conditional, a function template's parameter, a base, a capture, a closure copied (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
static Bag id(Bag b) { return b; }
static Bag pick(bool f, const Bag &a, const Bag &b) { return f ? a : b; }
template <class T> static int tsum(T t) { t.add(10); return t.sum(); }
struct Wide : Bag { int w; Wide(const Bag &b, int k) : Bag(b), w(k) {} };
struct Arr { Bag bs[2]; int k; };
int main() {
  Bag a = {}; a.add(1); a.add(2);
  const Bag &r = a; Bag b = r; b.add(4);
  std::printf("%d %d\n", id(a).sum(), a.sum());
  std::printf("%d %d\n", pick(true, a, b).sum(), pick(false, a, b).sum());
  std::printf("%d %d\n", tsum(a), a.sum());
  Wide w(b, 3); Wide x = w; x.add(100); std::printf("%d %d %d\n", w.sum(), x.sum(), x.w);
  Bag s = w; s.add(1); std::printf("%d %d\n", s.sum(), w.sum());
  x = w; std::printf("%d %d\n", x.sum(), x.n);
  auto f = [a]() { return a.sum(); }; auto g = f; std::printf("%d %d\n", f(), g());
  Bag c = true ? a : b; c.add(9); std::printf("%d %d\n", c.sum(), a.sum());
  return 0;
}
