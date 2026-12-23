// the attributes of a function are no part of a type that is deduced from its call (1.6.196)
#include <cstdio>
#include <type_traits>
#include <vector>
#include <utility>
template <class T> struct Nm { static int n() { return 0; } };
template <> struct Nm<int> { static int n() { return 1; } };
template <> struct Nm<int &> { static int n() { return 2; } };
template <> struct Nm<const char *> { static int n() { return 3; } };
template <class T> int k(T) { return Nm<T>::n(); }
template <class T> int kr(T &&) { return Nm<T>::n(); }
[[nodiscard]] int g() { return 4; }
[[nodiscard]] int &r() { static int v = 5; return v; }
[[nodiscard("p")]] const char *p() { return "s"; }
struct S { [[nodiscard]] int m() const { return 6; } [[nodiscard]] auto a() const { return 7; } [[deprecated]] int d = 8; [[nodiscard]] S(int x) : d(x) {} S() {} [[nodiscard]] virtual int v() { return 9; } };
struct [[nodiscard]] E { int q; };
[[nodiscard]] std::vector<int> vv() { return {1, 2, 3}; }
template <class T> [[nodiscard]] T id(T t) { return t; }
int over(int) { return 10; }
int over(const int &&) { return 11; }
int main() {
  auto x = g(); int (*fp)() = g; auto fq = &g; decltype(g()) y = 1; auto z = id(g());
  std::printf("%d %d %d %d %d\n", k(g()), kr(g()), k(r()), kr(r()), k(p()));
  std::printf("%d %d %d\n", (int)std::is_same_v<decltype(g()), int>, (int)std::is_same_v<decltype(x), int>, (int)std::is_same_v<decltype(fp), decltype(fq)>);
  std::printf("%d %d %d\n", (int)std::is_same_v<decltype(r()), int &>, (int)std::is_same_v<decltype(&S::m), int (S::*)() const>, (int)std::is_same_v<decltype(std::declval<S>().d), int>);
  S s(3), t; auto dd = s.d; std::printf("%d %d %d %d %d\n", s.m(), s.a(), k(dd), t.d, s.v());
  auto w = vv(); w = vv(); std::printf("%d %d\n", (int)w.size(), w[2] + y + z + fp() + fq());
  std::vector<int> u; for (int i : vv()) u.push_back(i); u.emplace_back(g()); std::printf("%d\n", (int)u.size());
  std::pair<int, int> pr{g(), r()}; auto [a, b] = pr; std::printf("%d %d\n", a, b);
  E e{1}; E f = id(e); std::printf("%d\n", f.q);
  return 0;
}
