#include <array>
#include <type_traits>
constexpr int c = 3; enum { E = 2 }; struct S { static constexpr int k = 4; int m; constexpr int sz() const { return 5; } }; template <class T> constexpr bool is4 = sizeof(T) == 4;
template <int N> int h() { if constexpr (N > 2 && c == 3) return N; else return -N; }
int f(std::array<int, 3> a, S s, std::integral_constant<int, 3> n) { int r = 0; const int loc = 5; const int t = r;
  if constexpr (a.size() == 3) r++; if constexpr (n == 3) r += 2; if constexpr (sizeof(s.m) == 4) r += 4; if constexpr (s.k == 4) r += 8; if constexpr (loc == 5) r += 16; if constexpr (is4<int> && !std::is_same_v<int, long>) r += 32;
  if constexpr (requires { s.m; }) r += 64; if constexpr (noexcept(t)) r += 128; if constexpr (E) r += 256; if constexpr (constexpr int q = 3; q > c) r += 512; auto l = [](auto x) { if constexpr (sizeof(x) == 4) return 1; else return 2; }; return r + l(3) + l(3L) + h<4>() + h<1>(); }
int main() { return (f({}, S{}, {}) == 1 + 2 + 4 + 8 + 16 + 32 + 64 + 128 + 256 + 3 + 3) ? 0 : 1; }
