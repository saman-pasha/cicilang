// Enumerations of one enumerator's name, and scoped ones of one name in two blocks and two lambdas (1.6.218): `auto z = Y::q;' was of the type of the first enumeration that has a q, a
// valid program refused, and `auto z = Z::q;' the word of an unscoped Z declared again
#include <cstdio>
enum class Color { red, green }; enum class Fruit { apple, red }; enum Old { o1, o2 };
namespace n { enum class Deep { red = 5 }; }
struct S { enum class In { red = 7 }; enum Un { u1 }; };
auto gf = Fruit::red;
int g() { enum class Z { q = 8 }; auto z = Z::q; return (int)z; }
int i() { enum class Y { q = 9 }; Y y = Y::q; auto z = Y::q; return (int)z + (int)y; }
int h() { int k = 0; { enum class Z { q = 1 }; auto z = Z::q; k += (int)z; } { enum class Z { r = 2 }; auto z = Z::r; k += (int)z; } return k; }
int main() {
  auto a = [](int k) { enum class Z { q = 3 }; auto z = Z::q; return (int)z + k; };
  auto b = [] { enum class Z { q = 4 }; auto z = Z::q; return (int)z; };
  auto f = Fruit::red; auto c = Color::red; auto d = n::Deep::red; auto s = S::In::red; auto o = Old::o2; auto u = S::u1;
  Fruit f2 = f; Color c2 = c; n::Deep d2 = d; S::In s2 = s; Old o3 = o; S::Un u2 = u;
  std::printf("%d %d %d %d %d\n", g(), i(), h(), a(1), b());
  std::printf("%d %d %d %d %d %d %d\n", (int)f2, (int)c2, (int)d2, (int)s2, o3, u2, gf == Fruit::red);
  return 0;
}
