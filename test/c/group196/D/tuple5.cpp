#include <cstdio>
#include <tuple>
#include <type_traits>
struct Q { int a; int b; };
template <std::size_t I> int &get(Q &q) { if (I == 0) return q.a; return q.b; }
template <> struct std::tuple_size<Q> : std::integral_constant<std::size_t, 2> {};
template <> struct std::tuple_element<0, Q> { using type = int; };
template <> struct std::tuple_element<1, Q> { using type = const int; };
template <std::size_t I> struct R3 { using type = long; };
struct W { int a; };
template <std::size_t I> int &get(W &q) { return q.a; }
template <> struct std::tuple_size<W> { enum { value = 1 }; };
template <std::size_t I> struct std::tuple_element<I, W> { typedef std::conditional_t<I == 0, const int, int> type; };
int main() {
  Q q{1, 2};
  auto &[x, y] = q;
  printf("%d %d\n", (int)std::is_same_v<decltype(x), int>, (int)std::is_same_v<decltype(y), const int>);
  W w{3};
  auto &[z] = w;
  printf("%d %d\n", (int)std::is_same_v<decltype(z), const int>, z);
  return 0;
}
