#include <cstdio>
#include <utility>
class C { int a = 5; public: int g() const { return a; } };
template <std::size_t I> int get(const C &c) { return c.g() + (int)I; }
template <> struct std::tuple_size<C> { enum { value = 3 }; };
template <std::size_t I> struct std::tuple_element<I, C> { using type = int; };
int main() { C c; auto [x, y, z] = c; printf("%d %d %d\n", x, y, z); return 0; }
