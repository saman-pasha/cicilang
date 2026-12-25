#include <cstdio>
#include <typeinfo>
int c = 0, d = 0;
struct S { int k; S(int k) : k(k) { ++c; } S(const S &o) : k(o.k) { ++c; } ~S() { ++d; } };
int f(S s) { return s.k; }
int g(const S &s) { return s.k; }
S mk() { return S(3); }
template <class T> T tt(T t) { return t; }
int main() {
  int n = (int)sizeof(f(S(1))) + (int)sizeof(g(S(2))) + (int)sizeof(mk()) + (int)sizeof(S(4).k) + (int)sizeof(tt(S(5)));
  std::printf("%d %d %d\n", n, c, d);
  bool b = noexcept(f(S(1))) || noexcept(mk()); std::printf("%d %d %d\n", b, c, d);
  decltype(f(S(1))) x = 1; decltype(mk().k) y = 2; __typeof__(g(S(3))) z = 3; std::printf("%d %d %d\n", x + y + z, c, d);
  const char *t = typeid(f(S(1))).name(); std::printf("%s %d %d\n", t, c, d);
  t = typeid(mk()).name(); std::printf("%s %d %d\n", t, c, d);
  int al = (int)__alignof__(g(S(1))); std::printf("%d %d %d\n", al, c, d);
  if (sizeof(f(S(1))) == 4 && g(S(9)) == 9) std::printf("%d %d\n", c, d);
  return 0;
}
