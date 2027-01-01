// std::swap's noexcept is a condition of type traits: a move that throws is caught through it, and a container's swap throws nothing
#include <cstdio>
#include <utility>
#include <vector>
struct T { int k; T(int k = 0) : k(k) {} T(const T &o) : k(o.k) {} T(T &&o) noexcept(false) : k(o.k) { if (k == 7) throw 7; } T &operator=(T &&o) noexcept(false) { k = o.k; if (k == 7) throw 8; return *this; } T &operator=(const T &) = default; ~T() {} };
struct G { const char *s; ~G() { std::printf("~%s ", s); } };
template <class F> void tr(const char *s, F f) { try { G g{s}; f(); std::printf("ok "); } catch (int e) { std::printf("caught %d ", e); } std::printf("\n"); }
int main() {
  std::vector<int> v{3, 2, 1}, v2;
  tr("containers", [&] { std::swap(v, v2); v = std::move(v2); });
  tr("throwing swap", [] { T a(7), b(1); std::swap(a, b); }); tr("throwing assign", [] { T a(3), b(7); std::swap(a, b); });
  tr("vector swap", [] { std::vector<T> a(2), b(3); std::swap(a, b); std::printf("%zu ", a.size()); });
  tr("pair", [] { std::pair<T, T> a(T(1), T(2)), b(T(3), T(4)); a.first.k = 7; std::swap(a, b); });
  tr("array", [] { T a[2] = {1, 7}, b[2] = {3, 4}; std::swap(a, b); }); tr("ints", [] { int a = 1, b = 2; std::swap(a, b); std::printf("%d ", a); });
  std::printf("%zu\n", v.size());
  return 0;
}
