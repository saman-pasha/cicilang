#include <cstdio>
#include <functional>
#include <vector>
#include <string_view>
#include <map>
#include <utility>
namespace n1 {
int go() { static const std::vector<std::function<int(int)>> m{[](int x) { return x; }, std::negate<int>{}}; return m[0](3) + m[1](3); }
}
namespace n2 {
int go() { static const std::vector<std::string_view> m{"ab", "c"}; static const std::vector<const char *> n{"x"}; return m[0].size() - 2 + n[0][0] - 'x'; }
}
namespace n3 {
int go() { static const std::map<std::string_view, int> m{{"ab", 1}, {"c", 2}}; return m.at("c") - 2; }
}
namespace n4 {
int go() { static std::function<int(int)> f = [](int x) { return x + 1; }; static const std::function<int(int)> g(std::negate<int>{}); return f(1) + g(2); }
}
namespace n5 {
struct B { std::map<int, int> m; std::vector<std::reference_wrapper<const int>> all() const { std::vector<std::reference_wrapper<const int>> v; for (const auto &p : m) v.push_back(std::cref(p.second)); return v; } };
int go() { B b; b.m[1] = 5; return b.all()[0] - 5; }
}
namespace n6 {
struct B { std::vector<std::pair<int, int>> m; std::vector<const int *> all() const { std::vector<const int *> v; for (const auto &[k, x] : m) v.push_back(&x); return v; } const int *one() const { for (const auto &[k, x] : m) if (k == 1) return &x; return nullptr; } };
int go() { B b; b.m.push_back({1, 5}); return *b.all()[0] - 5 + *b.one() - 5; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
}
