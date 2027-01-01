#include <cstdio>
#include <ranges>
#include <algorithm>
#include <vector>
#include <chrono>
#include <string>
#include <concepts>
#include <type_traits>
#include <utility>
#include <future>
namespace n1 {
namespace rv = std::views; namespace r = std::ranges;
int go() { for (int x : rv::iota(1, 6) | rv::reverse) printf("%d ", x); std::vector<int> v{ 3, 1, 2 }; r::sort(v); printf("%d %d\n", v[0], (int)r::equal(v, v)); return 0; }
}
namespace n2 {
int go() { namespace ch = std::chrono; namespace rv = std::views; for (int x : rv::iota(1, 4) | rv::reverse) printf("%d ", x); ch::seconds s(3); ch::milliseconds m = s; printf("%d\n", (int)m.count()); return 0; }
}
namespace n3 {
namespace a { namespace b { int f(int) { return 1; } struct S { int k; }; } namespace z = b; int g() { return z::f(2) + z::S{ 3 }.k; } } namespace y = a::b; namespace w = y;
int go() { printf("%d %d %d\n", a::g(), y::f(1), w::S{ 4 }.k); return 0; }
}
namespace n4 {
template <class A, class B> concept HasCR = requires { typename std::common_reference_t<A, B>; };
int go() { typedef const std::string &A; typedef const char *const &B; printf("%d%d%d%d", HasCR<A, B>, std::common_reference_with<A, B>, std::equality_comparable<std::string>, std::equality_comparable<const char *>); printf("%d%d\n", std::equality_comparable_with<std::string, const char *>, std::totally_ordered_with<std::string, const char *>); return 0; }
}
namespace n5 {
int go() { typedef const std::string &A; typedef const char *const &B; printf("%d ", std::is_same_v<std::common_reference_t<A, B>, std::string>); printf("%d ", std::is_same_v<decltype(false ? std::declval<A>() : std::declval<B>()), std::string>); printf("%d ", std::is_same_v<std::common_type_t<std::string, const char *>, std::string>); printf("%d %d\n", std::is_convertible_v<B, std::string>, std::is_convertible_v<A, std::string>); return 0; }
}
namespace n6 {
template <class T, class U> concept R1 = requires { static_cast<T>(std::declval<U>()); }; template <class T> concept H = requires { typename std::common_reference_t<T, T>; };
int go() { printf("%d%d%d%d%d\n", std::convertible_to<void, void>, std::is_convertible_v<void, void>, R1<void, void>, H<void>, std::common_reference_with<void, void>); return 0; }
}
namespace n7 {
void vf(); template <class T> T tf(); template <class T> T &&rf(int); template <class T> T rf(long); template <class T> decltype(rf<T>(0)) dv() noexcept;
template <class T> concept A = requires { static_cast<T>(vf()); }; template <class T> concept B = requires { std::declval<T>(); }; template <class T> concept C = requires { static_cast<T>(tf<T>()); }; template <class T> concept D = requires { rf<T>(0); }; template <class T> concept E = requires { dv<T>(); }; template <class T> concept G = requires { static_cast<T>(dv<T>()); };
int go() { printf("%d%d%d%d%d%d\n", A<void>, B<void>, C<void>, D<void>, E<void>, G<void>); return 0; }
}
namespace n8 {
int go() { std::promise<void> p; auto f = p.get_future(); p.set_value(); f.get(); printf("ok\n"); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
}
