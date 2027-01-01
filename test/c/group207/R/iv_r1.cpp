#include <functional>
#include <algorithm>
#include <vector>
#include <cstdio>
namespace n1 {
template <class... T> struct Ov { template <class... U> static int m(U... u) { auto l = [&](auto f) { return f(T(u)...); }; return l([](auto... x) { int k[] = { x... }; return k[0] + k[1]; }); } };
int go() { printf("%d\n", Ov<int, int>::m(1, 2)); return 0; }
}
namespace n2 {
struct P { int a, b; };
template <class... T> struct L { template <class... U> static int m(U... u) { P a[] = { { int(T(u)), 1 }... }; int s = 0; for (P &p : a) s = s * 10 + p.a; return s; } };
int go() { printf("%d\n", L<int, char, long>::m(1, 2, 3)); return 0; }
}
namespace n3 {
template <class... T> struct L { template <class... U> static int m(U... u) { int s = 0; int dummy[] = { (s += sizeof(T) + u, 0)... }; (void)dummy; return s; } template <class... U> static constexpr int k = (__is_same(T, U) + ... + 0); template <class... U> static int z(U...) { const bool b[] = { __is_same(T, U)... }; return b[0] * 10 + b[1]; } };
int go() { printf("%d %d %d\n", L<int, char>::m(1, 2), L<int, char>::k<int, long>, L<int, char>::z(1, 2)); return 0; }
}
namespace n4 {
template <class... T> struct L { int s = 0; template <class... U> L(U... u) { int d[] = { 0, ((void)(s = s * 10 + (T)u), 0)... }; (void)d; } template <int... I> int g() { int e[] = { I..., int(sizeof(T) * I)... }; int r = 0; for (int x : e) r = r * 10 + x; return r; } };
int go() { L<int, char> l(3, 4L); printf("%d %d\n", l.s, l.g<1, 2>()); return 0; }
}
namespace n5 {
template <class... L> struct ov : L... { using L::operator()...; };
template <class... L> ov(L...) -> ov<L...>;
int go() {
  const auto f = []() mutable { return 4; };
  int n = 0;
  auto g = [n]() mutable { return ++n; };
  std::function<int()> h = g;
  const std::function<int()> &ch = h;
  std::vector<int> v(3);
  std::generate(v.begin(), v.end(), [k = 0]() mutable { return k++; });
  ov o{[k = 1](int a) mutable { return a + k++; }, [](const char *) { return 9; }};
  std::printf("%d %d %d %d %d %d %d %d\n", f(), g(), ch(), ch(), v[2], o(1), o(1), o("a"));
  auto q = [n](auto d) mutable { n += d; return n; };
  q(2); std::printf("%d\n", q(3));
  return 0;
}
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
}
