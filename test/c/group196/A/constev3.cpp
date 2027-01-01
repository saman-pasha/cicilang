// -Wconstant-evaluated: a call that such a place writes itself (1.6.218)
#include <type_traits>
constexpr int f1(int x) { if constexpr (std::is_constant_evaluated()) return x; else return 1; }
constexpr int f2(int x) { if (std::is_constant_evaluated()) return x; return 1; }
constexpr int f3(int x) { if constexpr (__builtin_is_constant_evaluated()) { return x; } return 1; }
constexpr int f4(int x) { if constexpr (!std::is_constant_evaluated() || sizeof(x) == 1) { return x; } return 1; }
int f5(int x) { if (std::is_constant_evaluated()) return x; return 1; }
static_assert(std::is_constant_evaluated());
constexpr bool b = std::is_constant_evaluated();
template <class T> constexpr int f6(T x) { if constexpr (std::is_constant_evaluated()) return x; else return 1; }
int main() { return f1(1) + f6(2) + f6(3L); }
static_assert(sizeof(std::is_constant_evaluated()) == 1);
#define ICE std::is_constant_evaluated()
constexpr int viamacro = ICE + 2;
namespace mine { constexpr bool is_constant_evaluated() { return true; } }
static_assert(mine::is_constant_evaluated());
int locals(int v) {
  const double td = std::is_constant_evaluated(); int ti = std::is_constant_evaluated(); const int tc = std::is_constant_evaluated();
  const int &tr = std::is_constant_evaluated(); static int ts = std::is_constant_evaluated();
  return (int)td + ti + tc + tr + ts;
}
