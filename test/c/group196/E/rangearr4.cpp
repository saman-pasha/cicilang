extern "C" int printf(const char *, ...);
#include <vector>
#include <map>
#include <string>
struct S { int f() { return 1; } int f() const { return 2; } };
template <class T> int k(T &) { return 1; } template <class T> int k(const T &) { return 2; }
int main() {
  std::vector<S> v(1); const std::vector<S> cv(1); std::map<int, S> m; m[1]; S a[1];
  for (const auto &x : v) printf("%d%d ", x.f(), k(x)); for (auto const &x : v) printf("%d%d ", x.f(), k(x)); for (auto &x : v) printf("%d%d ", x.f(), k(x)); for (auto &x : cv) printf("%d%d ", x.f(), k(x)); for (auto x : cv) printf("%d%d ", x.f(), k(x)); for (const auto x : v) printf("%d%d ", x.f(), k(x)); for (auto &&x : cv) printf("%d%d ", x.f(), k(x));
  for (const auto &x : m) printf("%d ", x.second.f()); for (auto &x : m) printf("%d ", x.second.f()); for (const auto &[i, x] : m) printf("%d ", x.f()); for (auto &[i, x] : m) printf("%d ", x.f());
  for (const auto &x : a) printf("%d%d ", x.f(), k(x)); for (auto const &x : a) printf("%d%d ", x.f(), k(x)); for (auto const x : a) printf("%d%d ", x.f(), k(x)); for (auto &x : a) printf("%d%d ", x.f(), k(x)); for (const S &x : a) printf("%d%d ", x.f(), k(x)); for (auto x : a) printf("%d%d ", x.f(), k(x));
  for (const auto *const p : {&a[0]}) printf("%d ", p->f()); S *ps[1] = {a}; for (const auto *p : ps) printf("%d ", p->f()); for (auto *const p : ps) printf("%d ", p->f()); for (auto const *p : ps) printf("%d ", p->f());
  for (volatile auto x : {1}) printf("%d ", (int)x); for (static_cast<void>(0); const auto &x : a) printf("%d ", x.f()); for (std::vector<S>::const_reference x : v) printf("%d ", x.f()); printf("\n");
}
