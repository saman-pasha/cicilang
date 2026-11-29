// what 1.6.68's aliases keep, each as clang++ builds it: a file's alias and typedef of an instance as a template's argument,
// of a class template's specialization and of a variable template, the program's own among them, and a block's typedef of a
// class declared and not defined, behind a pointer
#include <cstdio>
#include <tuple>
#include <type_traits>
#include <variant>
using VS = std::variant<int, long>;
typedef std::variant<int, long, char> VT;
using TS = std::tuple<int, long, char>;
using I = int;
template <class T> constexpr int sz = (int)std::variant_size<T>::value;
struct C;
int main() {
  std::printf("%zu %zu %zu %zu\n", std::variant_size<VS>::value, std::variant_size_v<VS>, std::variant_size_v<VT>, std::tuple_size_v<TS>);
  std::printf("%d %d %d\n", (int)std::is_same_v<I, int>, sz<VS>, sz<VT>);
  typedef C IC; IC *p = nullptr; using JC = C; JC *q = p;
  std::printf("%d\n", p == q);
  typedef int II; typedef II *IP; int x = 4; IP ip = &x; std::printf("%d\n", *ip);
  return 0;
}
