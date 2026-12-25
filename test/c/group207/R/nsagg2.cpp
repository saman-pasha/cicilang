// CASTS TO A NAMESPACE'S PLAIN STRUCTS THAT BUILD (1.6.219)
#include <string>
#include <vector>
#include <cstdio>
struct K { int v; K(int a, int b = 2) : v(a + b) {} }; namespace n { struct Q { int v; }; struct K { int v; explicit K(int a) : v(a) {} operator int() const { return v; } }; int g(int a) { return a; } }
struct Src { operator K() const { return K(4); } };
int main() {
  int a = ::K(1).v + n::K(3) + ::n::g(4) + n::Q{5}.v + static_cast<::K>(6).v; Src s; auto k = ::K(s); auto t = std::string("abc") + std::string(2, 'x'); auto v = std::vector<int>(3);
  auto u = ::std::string(t); auto w = n::K(n::K(2)); double d = 2.5; auto e = ::K(d);
  std::printf("%d %d %s %zu %s %d %d\n", a, k.v, t.c_str(), v.size(), u.c_str(), w.v, e.v); return 0;
}
