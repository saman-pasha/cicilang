#include <cstdio>
template <class T> T f1(T t) { return t + 1; }
template <class T> T f2(T t) { return f1(t) + 1; }
template <class T> T f3(T t) { return f2(t) + 1; }
template <class T> T f4(T t) { return t + 4; }
template <class T> auto f5(T t) { return f4(t); }
template <class T> const T &r6(const T &t) { return t; }
template <class T, int N> T (&arr())[N] { static T a[N] = {1, 2, 3}; return a; }
template <class T> struct C { T t; T get() { return t; } T add(T x) { return get() + x; } template <class U> U as(U u) { return (U)(t + u); } static T st(T x) { return x * 2; } C(T t) : t(t) {} C twice() { return C(t * 2); } };
template <class T> int only(T t) { return f1(t) * 3; }
struct S { int k; template <class T> S(T t) : k((int)t) {} S(const S &o) : k(o.k + 1) {} operator int() const { return k; } };
template <class T> int ptr(T t) { return (int)t; }
template <class T> int ex(T t) { return (int)t + 100; }
int over(int) { return 1; } int over(double) { return 2; }
static_assert(sizeof(ex(1.5f)) == sizeof(int), "");
template int ex<float>(float);
extern template int ex<int>(int); template int ex<int>(int);
int gz = f3(1); int gs = sizeof(f3(1L)); decltype(f2(1u)) gu = f2(1u);
int main() {
  int c = 1; bool b = sizeof(f3(2)) == 4;
  auto x = c ? f1(3) : f1(4); auto y = c ? f2(3L) : f2(4L); decltype(auto) z = r6(x);
  for (int q : arr<int, 3>()) c += q;
  for (auto q : arr<short, 3>()) c += q;
  C<int> o(5); C<long> p(6);
  int n = (int)sizeof(o.add(1)) + (int)sizeof(p.twice().as(1.5)) + (int)sizeof(C<short>::st(1)) + (int)sizeof(only(2)) + (int)noexcept(only('c'));
  int (*fp)(short) = ptr<short>; int m = (int)sizeof(ptr((short)1)) + fp(7);
  S s = S(2.5); int t = (int)sizeof(S(3)) + (int)sizeof(S('c').k) + S(4L);
  auto l = [&](auto v) { return f4(v) + o.add(v); }; int w = (int)sizeof(l(1)) + l(2);
  const char *e = sizeof(f5(1)) == 4 ? "four" : "other";
  int v = over(f5(1)) + over(f5(1.0));
  std::printf("%d %d %d %ld %d %d %d %d %d %s %d %d %d %u\n", b, c, x, y, z, n, m, t, w, e, v, gz, gs, gu);
  switch (sizeof(f4('x'))) { case sizeof(f4('y')): std::printf("one\n"); break; default: std::printf("no\n"); }
  if constexpr (sizeof(C<int>(1).twice()) == 4) std::printf("%d %d\n", C<int>(4).twice().get(), p.twice().as(2));
  int k[sizeof(f1((short)1))] = {1, 2}; std::printf("%d %d\n", (int)sizeof k, ex(2.0f) + ex(1));
  return (int)s - 2;
}
