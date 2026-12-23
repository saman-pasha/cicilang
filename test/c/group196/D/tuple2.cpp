#include <cstdio>
#include <utility>
namespace n { struct W { int a; int b; int c; }; template <std::size_t I> int &get(W &w) { if constexpr (I == 0) return w.c; else return w.a; } }
namespace std { template <> struct tuple_size<n::W> { static constexpr size_t value = 2; }; template <size_t I> struct tuple_element<I, n::W> { using type = int; }; }
int main() { n::W w{1, 2, 3}; auto &[x, y] = w; x = 30; printf("%d %d %d %d\n", x, y, w.c, (int)(&y == &w.a)); return 0; }
