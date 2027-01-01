#include <cstdio>
#include <compare>
#include <concepts>
template <class T> concept Num = std::integral<T> || std::floating_point<T>; template <class T> concept Sized = requires(const T &t) { { t.size() } -> std::convertible_to<int>; };
struct V3 { int x, y, z; auto operator<=>(const V3 &) const = default; int size() const { return 3; } }; struct W { double d; std::partial_ordering operator<=>(const W &o) const { return d <=> o.d; } bool operator==(const W &) const = default; };
int k(Num auto x) { return 1; } int k(Sized auto const &x) { return 2; } int k(...) { return 3; } template <class T> requires Num<T> T sq(T x) { return x * x; } template <Sized T> int sq(const T &t) { return t.size() * 100; }
template <class T> struct Box { T v; int kind() requires std::integral<T> { return 1; } int kind() requires (!std::integral<T>) { return 2; } explicit(sizeof(T) > 4) Box(T x) : v(x) {} }; template <auto N, auto... Ms> constexpr auto sum() { if constexpr (sizeof...(Ms) == 0) return N; else return N + sum<Ms...>(); }
struct Str { char d[8]{}; consteval Str(const char *s) { for (int i = 0; s[i]; ++i) d[i] = s[i]; } }; template <Str S> const char *lit() { return S.d; } enum class E { a, b, c }; const char *nm(E e) { using enum E; switch (e) { case a: return "a"; case b: return "b"; default: return "c"; } }
constinit int ci = sum<1, 2, 3>(); struct Agg { int a = 1; int b = a + 1; int c = b * 2; };
int main() { V3 a{1, 2, 3}, b{1, 3, 0}; std::printf("%d %d %d %d\n", a < b, a == b, (a <=> b) < 0, a >= b); W w{1.5}, u{2}; std::printf("%d %d %d\n", w < u, w != u, w == w); std::printf("%d %d %d %d %d\n", k(1), k(a), k("s"), sq(3), sq(a)); std::printf("%d %d %d\n", Box<int>(1).kind(), Box<double>(1).kind(), ci); std::printf("%s %s\n", lit<"hey">(), nm(E::b));
  Agg g{.a = 5, .c = 1}; std::printf("%d %d %d\n", g.a, g.b, g.c); auto l = []<class T>(T x, T y) { return x + y; }; std::printf("%d\n", l(2, 3)); int arr[] = {3, 1, 2}; for (int n = 0; int x : arr) std::printf("%d%c", x, ++n == 3 ? '\n' : ' '); }
