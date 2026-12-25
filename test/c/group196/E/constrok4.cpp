#include <vector>
#include <string>
#include <concepts>
#include <cstdio>
template <typename T> concept Sized = requires(const T &t) { { t.size() } -> std::convertible_to<std::size_t>; typename T::value_type; };
template <typename T> concept Printable = std::integral<T> || std::floating_point<T> || requires(T t) { t.print(); };
struct P { void print() const { std::puts("P"); } };
void show(const Printable auto &x) { if constexpr (requires { x.print(); }) x.print(); else if constexpr (std::integral<std::remove_cvref_t<decltype(x)>>) std::printf("%d\n", (int)x); else std::printf("%.1f\n", (double)x); }
template <Sized... Cs> std::size_t total(const Cs &... cs) { return (cs.size() + ... + 0); }
template <typename T> requires (!Sized<T>) std::size_t total(T) { return 77; }
template <typename T, typename U> requires std::same_as<T, U> && (sizeof(T) > 1) int both(T, U) { return 1; }
template <typename T, typename U> int both(T, U) { return 2; }
template <typename K> struct Box { K k; void set(K v) requires std::integral<K> { k = v; } void set(K v) requires (!std::integral<K>) { k = v + v; } };
Sized auto mk() { return std::vector<int>{1, 2, 3}; }
template <std::integral T, T... Vs> constexpr T sum = (Vs + ... + 0);
int main() {
  show(3); show(2.5); show(P{});
  std::vector<int> v{1, 2, 3}; std::string s("ab");
  std::printf("%zu %zu %zu %zu\n", total(v, s), total(v), total(), total(5));
  std::printf("%d %d %d\n", both(1, 2), both('a', 'b'), both(1, 2.0));
  Box<int> a; Box<double> b; a.set(4); b.set(1.5); std::printf("%d %.1f %zu\n", a.k, b.k, mk().size());
  static_assert((sum<int, 1, 2, 3>) == 6); static_assert((Sized<std::string>) && !(Sized<int>));
  std::printf("%d\n", (sum<int, 4, 5>) - (sum<int, 1>));
}
