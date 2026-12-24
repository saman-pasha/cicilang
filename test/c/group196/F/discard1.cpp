#include <cstdio>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } };
T g(int k) { return T(k); } T h(int k) { T t(k); return t; }
struct S { T m(int k) { return T(k); } virtual T w(int k) { return h(k); } static T s(int k) { return T(k); } };
template <class X> T tm(X x) { h((int)x); return h((int)x + 1); }
int f() { std::printf("f "); return 1; }
int main() { g(1); h(2); std::printf("|\n"); S s; s.m(3); s.w(4); S::s(5); S *p = &s; p->w(6); std::printf("|\n"); T (*q)(int) = h; q(7); (*q)(8); std::printf("|\n"); tm(1.5); std::printf("|\n");
  int c = f(); c ? h(1) : h(2); c ? h(1) : T(2); h(3), h(4), f(); int x = (h(5), 6); std::printf("%d|\n", x); (void)h(9), (void)(f(), h(10)); static_cast<void>(h(11)); std::printf("|\n");
  try { h(1), throw 2; } catch (int) { std::printf("caught\n"); } auto l = [](int k) { return T(k); }; l(12); std::printf("|\n"); for (h(1); c < 3; h(c), c++) f(); std::printf("|\n"); return 0; }
