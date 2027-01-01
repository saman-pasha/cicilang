#include <cstdio>
#include <utility>
struct P { int a; int b; template <std::size_t I> int get() const { if constexpr (I == 0) return b * 10; else return a * 100; } };
template <> struct std::tuple_size<P> : std::integral_constant<std::size_t, 2> {};
template <std::size_t I> struct std::tuple_element<I, P> { using type = int; };
int main() { P p{1, 2}; auto [x, y] = p; printf("%d %d\n", x, y); return 0; }
