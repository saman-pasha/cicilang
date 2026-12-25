// ... in noexcept, explicit, a constraint, a concept and an alignment (1.6.218)
#include <cstdio>
#include <type_traits>
constexpr bool ce() { return std::is_constant_evaluated(); }
void f() noexcept(ce());
struct S { void m() noexcept(ce()) {} explicit(ce()) S(int) {} S() {} explicit(!ce()) S(long) {} void k() noexcept(!ce()) {} };
template <class T> void g(T) noexcept(ce() && sizeof(T) == 4) {}
template <bool B> struct X { static constexpr int v = B ? 1 : 2; };
template <int N = ce() + 3> int h() { return N; }
template <class T> requires (ce()) int rq(T) { return 1; }
template <class T> int rq(T) { return 2; }
template <class T> concept CC = ce();
int main() {
  auto l = []() noexcept(ce()) {};
  void (*p)() noexcept(ce()) = nullptr; (void)p;
  std::printf("%d %d %d %d %d %d\n", noexcept(f()), noexcept(S().m()), noexcept(S().k()), noexcept(g(1)), noexcept(g('a')), noexcept(l()));
  std::printf("%d %d\n", std::is_convertible<int, S>::value, std::is_convertible<long, S>::value);
  std::printf("%d %d %d %d\n", X<ce()>::v, h(), rq(1), CC<int>);
  std::printf("%d\n", noexcept(p()));
  alignas(ce() ? 16 : 4) int al; std::printf("%zu\n", alignof(decltype(al)));
  int n = 3; int q = new int[ce() ? 2 : 3] == nullptr; std::printf("%d %d\n", q, n);
}
