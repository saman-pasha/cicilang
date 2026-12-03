// intptrscpp.cpp -- C++'s casts of an integer narrower than a pointer, widened by its sign before it is one (1.6.97), as
// clang++ widens them: reinterpret_cast and a C cast of a signed char's, a short's, an int's and a scoped enumerator's
// value, and of an unsigned's, which keeps its width
#include <cstdio>
#include <cstdint>
enum class E : int { minus = -1 };
template <class T> std::uintptr_t as_ptr(T k) { return reinterpret_cast<std::uintptr_t>(reinterpret_cast<void *>(k)); }
int main() {
  signed char c = -1; short s = -1; int i = -1; unsigned u = -1;
  void *ps[] = {reinterpret_cast<void *>(c), (void *)s, (void *)static_cast<int>(E::minus), reinterpret_cast<void *>(static_cast<long>(i))};
  for (int k = 0; k < 4; k++) std::printf("%lx ", static_cast<unsigned long>(reinterpret_cast<std::uintptr_t>(ps[k])));
  std::printf("%lx %lx\n", static_cast<unsigned long>(as_ptr(i)), static_cast<unsigned long>(as_ptr(u)));
  return 0;
}
