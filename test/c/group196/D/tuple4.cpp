#include <cstdio>
#include <tuple>
#include <type_traits>
struct P { int a; double b; template <int I> auto &get() { if constexpr (I == 0) return a; else return b; } };
template <> struct std::tuple_size<P> { static constexpr int value = 2; };
template <int I> struct Elem { using type = int; };
template <> struct Elem<1> { using type = const double; };
template <std::size_t I> struct std::tuple_element<I, P> : Elem<I> {};
int main() {
  P p{1, 2.5};
  auto &[x, y] = p;
  printf("%d %d\n", (int)std::is_same_v<decltype(x), int>, (int)std::is_same_v<decltype(y), const double>);
  printf("%d %d\n", (int)std::is_same_v<decltype((x)), int &>, (int)std::is_reference_v<decltype(y)>);
  return 0;
}
