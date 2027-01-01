#include <cstdio>
#include <flat_set>
#include <span>
#include <mdspan>
#include <limits>
namespace n3 {
int go() { std::flat_set<int> s; s.insert(5); return *s.begin() - 5; }
}
namespace n5 {
int go() { return std::dynamic_extent == (unsigned long)-1; }
}
namespace n6 {
int go() { std::extents<int, 2, std::dynamic_extent> e(6); return e.extent(0) * 10 + e.extent(1); }
}
namespace n7 {
inline constexpr unsigned long dyn = std::numeric_limits<unsigned long>::max(); template <unsigned long... N> struct E { static constexpr int k = ((N == dyn) + ...); unsigned long a[sizeof...(N)] = { N... }; };
int go() { E<2, dyn, 3> e; return e.k * 10 + e.a[0] + (e.a[1] == dyn); }
}
namespace n9 {
int go() { int d[12]{}; std::mdspan<int, std::extents<int, 2, std::dynamic_extent>> f(d, 6); f[1, 2] = 100; printf("%d\n", d[8]); return 0; }
}
int main() {
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n9::go());
}
