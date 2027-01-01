// closures made in their objects, conditions as branches in C++ (1.6.196)
extern "C" int printf(const char *, ...);
#include <functional>
struct T { int v; T(int x) : v(x) {} };
int main() {
  T t(1); int a = 2;
  auto l = [t, &a](int k) { return t.v + a + k; };
  const auto m = [=] { return a * 2; };
  auto n = [] { return 7; };
  std::function<int(int)> f = l;
  auto g = [l, x = a + 1](int y) mutable { x += y; return l(x); };
  auto h = g;
  printf("%d %d %d %d %d %d\n", l(3), m(), n(), f(4), g(5), h(6));
  int (*p)() = n;
  auto r = [&]() { auto q = [&] { return a; }; return q(); };
  static auto st = [a](int z) { return a + z; };
  printf("%d %d %d\n", p(), r(), st(4));
  if (!(a && t.v > 5) || !p) a = 9;
  std::function<bool(int)> nf; if (!nf) a++; if (!!f && !nf) a++;
  printf("%d\n", a);
}
