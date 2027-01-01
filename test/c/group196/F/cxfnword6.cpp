int nc();
int ov(int k) { return nc() + k; }
constexpr int ov(long k) {
  return nc() + k; }
inline constexpr int ov(char) { return nc(); }
namespace n { constexpr int g() { return nc(); } namespace m { constexpr int g(int k) { return nc() + k; } } }
struct O { static constexpr int f(int k); int v; constexpr int g() const; constexpr O(int k); };
constexpr int O::f(int k) { return nc(); }
constexpr int O::g() const { return nc() + v; }
constexpr O::O(int k) : v(nc()) { }
struct W { struct I { constexpr int h() { return nc(); } }; };
extern "C" constexpr int ce() { return nc(); }
static constexpr int st() { return nc(); }
constexpr int shl() { return 1 << 40; }
constexpr int trap() { __builtin_unreachable(); return 1; }
int main() { return 0; }
