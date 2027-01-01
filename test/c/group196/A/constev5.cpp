// ... by an operator whose left operand decides, and a function template's
#include <type_traits>
enum E { A = __builtin_is_constant_evaluated(), B = std::is_constant_evaluated() ? 3 : 4 };
int a[std::is_constant_evaluated() ? 2 : 3];
template <bool X> struct S { static constexpr bool v = X; };
struct Bf { int x : std::is_constant_evaluated() ? 4 : 5; };
constexpr int g(bool c) { return c && std::is_constant_evaluated(); }
constexpr int h1 = g(true);
constexpr int h2 = g(std::is_constant_evaluated());
constexpr int h3 = true || std::is_constant_evaluated();
constexpr int h4 = false ? std::is_constant_evaluated() : 2;
const int h5 = std::is_constant_evaluated();
int h6 = std::is_constant_evaluated();
constinit int h7 = std::is_constant_evaluated();
static const int h8 = 1 + __builtin_is_constant_evaluated();
struct M { static constexpr bool z = std::is_constant_evaluated(); int k = std::is_constant_evaluated(); };
int main() {
  int q[__builtin_is_constant_evaluated() ? 2 : 3];
  switch (1) { case std::is_constant_evaluated(): break; }
  constexpr int r = std::is_constant_evaluated();
  static constexpr int r2 = std::is_constant_evaluated();
  static_assert(std::is_constant_evaluated() && !std::is_constant_evaluated() == false, "x");
  if constexpr (true && std::is_constant_evaluated()) { q[0] = 1; }
  const bool t = std::is_constant_evaluated();
  if (__builtin_is_constant_evaluated()) q[1] = 2;
  auto l = []() constexpr { if constexpr (std::is_constant_evaluated()) return 1; else return 2; };
  M m; (void)m; (void)t;
  return h1 + h2 + h3 + r + r2 + l() - l() + q[0] - q[0];
}
