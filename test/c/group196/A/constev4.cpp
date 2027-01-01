// ... of a class's members and of a class template's
#include <type_traits>
struct M {
  static constexpr bool z =
      std::is_constant_evaluated();
  int k = std::is_constant_evaluated();
  static const int y = std::is_constant_evaluated() ? 1 : 2;
  static inline int w = std::is_constant_evaluated();
  unsigned b : std::is_constant_evaluated() ? 3 : 4;
  int arr[std::is_constant_evaluated() ? 3 : 4];
  enum { A = std::is_constant_evaluated() };
  static_assert(std::is_constant_evaluated());
  void f() noexcept(std::is_constant_evaluated());
};
template <class T> struct TM { static constexpr bool z = std::is_constant_evaluated(); unsigned b : std::is_constant_evaluated() ? 3 : 4; };
TM<int> tm; bool q = TM<int>::z;
template <class T> struct D6 { static_assert(std::is_constant_evaluated() || sizeof(T) == 1); };
D6<int> d6;
template <class T> struct D7 { union { int u; float f; }; static_assert(std::is_constant_evaluated()); enum { q = std::is_constant_evaluated() ? 1 : 2 }; };
D7<int> d7;
