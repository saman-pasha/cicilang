// what the rules of nullptr's operands and arguments keep (1.6.74): a class's and an enumeration's own operators, a member's
// pointer parameters, and a constant class returned from a constexpr function
#include <cstdio>
#include <cstddef>
enum E { A = 1 };
enum class F { B = 2 };
int operator<<(E e, std::nullptr_t) { return 10 + e; }
int operator+(F f, std::nullptr_t) { return 20 + (int)f; }
struct S {
  int v;
  int operator+(int *p) const { return v + (p ? 1 : 2); }
  int operator-(std::nullptr_t) const { return v - 1; }
  int take(int *p) const { return p ? 1 : 0; }
  int none(std::nullptr_t) const { return 7; }
  int any(const void *p) const { return p ? 3 : 4; }
};
struct P { int x, y; constexpr int sum() const { return x + y; } };
constexpr P make(int a) { return {a, a * 2}; }
constexpr P origin = make(7);
static_assert(origin.sum() == 21, "sum");
int main() {
  E e = A; F f = F::B; S s{5};
  std::printf("%d %d %d %d %d %d %d %d\n", e << nullptr, f + nullptr, s + nullptr, s - nullptr, s.take(nullptr), s.none(nullptr), s.any(nullptr), origin.y);
  return 0;
}
