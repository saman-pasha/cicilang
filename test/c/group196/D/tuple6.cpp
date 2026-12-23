#include <cstdio>
#include <tuple>
#include <type_traits>
struct W { int a; };
template <std::size_t I> int &get(W &q) { return q.a; }
template <> struct std::tuple_size<W> { enum { value = 1 }; };
struct Base { using type = const int; };
template <> struct std::tuple_element<0, W> : Base {};
template <class T> void who(T &) { printf("%d\n", (int)std::is_const_v<T>); }
int main() {
  W w{3};
  auto &[z] = w;
  decltype(z) k = 5;
  printf("%d %d\n", (int)std::is_same_v<decltype(z), const int>, k);
  who(k);
  return 0;
}
