// AUTOS WHOSE INITIALIZERS NAME ANOTHER OBJECT OF THE NAME, OR AN EARLIER DECLARATOR (1.6.219)
#include <vector>
struct N { int x; static constexpr int k = 3; }; namespace n { int z = 4; int w = 5; }
template <class T> auto id(T t) { return t; }
int main() {
  auto s = ({ int s = 1; s + 2; }); auto x = N{7}.x; auto z = n::z; auto w = [w = 3] { return w; }(); auto k = N::k;
  auto x1 = N{.x = 3}, x2 = N{4}; N p{8}; { auto x = p.x; s += x; }
  auto f = [](auto f) { return f + 1; }; auto id2 = id<int>(2); std::vector<int> v{1, 2}; auto size = v.size();
  auto &r = s; auto *q = &s; auto y{5}; const auto u = s; for (auto i = 0, j = 1; i < j; ++i) s += i;
  auto sz = sizeof(int), t2 = sizeof(p);
  return s + x + z + w + k + x1.x + x2.x + f(1) + id2 + (int) size + r + *q + y + u + (int) sz + (int) t2;
}
