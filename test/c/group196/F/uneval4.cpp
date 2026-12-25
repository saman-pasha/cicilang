#include <memory>
struct N { N(int) {} };
template <class, class A, class... Bs> inline const bool hi = false;
template <class A, class... Bs> inline const bool hi<decltype((void)std::declval<A>().construct(std::declval<Bs>()...)), A, Bs...> = true;
template <class A, class... Bs> inline const bool hc = hi<void, A, Bs...>;
static_assert(hc<std::allocator<int>, int *, int>);
static_assert(hc<std::allocator<int>, int *>);
static_assert(hc<std::allocator<N>, N *, int>);
static_assert(hc<std::allocator<N>, N *>);
static_assert(std::__has_construct_v<std::allocator<int>, int *, int>);
static_assert(std::__has_construct_v<std::allocator<N>, N *>);
int main() { return 0; }
