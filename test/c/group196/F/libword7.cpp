#include <memory>
struct N { N() = delete; N(int) {} };
struct M { N n; };
struct K { const int k; };
struct R { int &r; };
struct D { ~D() = delete; };
union U { N n; int i; };
int main() {
  auto q = std::make_unique<M>();
  auto r = std::make_unique<K>();
  auto s = std::make_unique<R>();
  auto u = std::make_unique<U>();
  return 0;
}
