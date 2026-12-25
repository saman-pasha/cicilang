// elements of a std::vector (1.6.214)
#include <cstdio>
#include <vector>
#include <type_traits>
#include <vector.pl>
struct Bag { vector<int> v; int n; Bag() : n(0) {} void add(int x) { push(v, x); n++; } int sum() const { int s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; } };
int main() {
  Bag a; a.add(1); a.add(2);
  std::vector<Bag> bs; bs.push_back(a); bs.push_back(a); bs[0].add(5); std::printf("%d %d %d\n", bs[0].sum(), bs[1].sum(), a.sum());
  std::vector<Bag> cs = bs; cs[1].add(7); std::printf("%d %d %zu\n", cs[1].sum(), bs[1].sum(), cs.size());
  for (Bag b : bs) { b.add(1); std::printf("%d ", b.sum()); } std::printf("%d\n", bs[0].sum());
  std::printf("%d %d\n", std::is_copy_constructible_v<Bag>, std::is_copy_assignable_v<Bag>);

  return 0;
}
