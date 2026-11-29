// stdexceptsizes.cpp (1.6.69): libc++'s exception classes named by sizeof and alignof alone, and as an array member of a
// class that nothing else names -- each the class's whole layout, as clang++ lays it (1.6.68's rule: a lazy class's member of
// a header's class loads that class, an array's element too, and sizeof and alignof load the class they name)
#include <cstdio>
#include <stdexcept>
struct H { std::runtime_error e[2]; int n; };
template <class T> struct W { T a[3]; };
int main() {
  std::printf("%zu %zu %zu %zu\n", sizeof(std::runtime_error), sizeof(std::logic_error), alignof(std::out_of_range), sizeof(std::invalid_argument));
  std::printf("%zu %zu %zu\n", sizeof(H), sizeof(W<std::overflow_error>), alignof(W<std::range_error>));
  return 0;
}
