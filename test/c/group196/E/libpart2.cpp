#include <type_traits>
#include <utility>
struct NoD { ~NoD() = delete; }; struct A { std::pair<int, NoD> p; };
static_assert(!__is_destructible(A), "x"); static_assert(!std::is_destructible<A>::value, "y"); static_assert(!__is_constructible(A), "z"); static_assert(!std::is_destructible<std::pair<int, NoD>>::value, "w");
int main() { return 0; }
