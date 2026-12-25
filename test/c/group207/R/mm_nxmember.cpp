#include <functional>
#include <cstdio>
#include <type_traits>
struct K { int k; bool operator<(const K &o) const { return k < o.k; } };
struct L { template <class T, class U> constexpr bool operator()(T &&t, U &&u) const noexcept(noexcept(bool(std::forward<T>(t) < std::forward<U>(u)))) { return std::forward<T>(t) < std::forward<U>(u); }
  template <class T> int m(T t) noexcept(sizeof(T) > 4) { return 1; } };
int main() { L l; int a = 1, b = 2; K c{1}, d{2}; std::printf("%d %d %d\n", (int) std::invoke(l, a, b), (int) noexcept(l(a, b)), (int) noexcept(l(c, d)));
  std::printf("%d %d %d\n", noexcept(l.m(1)), noexcept(l.m(1.0)), (int) noexcept(std::ranges::less{}(c.k, d.k)));
  std::printf("%d %d\n", std::is_nothrow_invocable_v<L &, int &, int &>, 0); }
