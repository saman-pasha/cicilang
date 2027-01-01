#include <cstdio>
#include <functional>
struct K { int v; static int live; K(int x = 0) : v(x) { live++; } K(const K &o) : v(o.v + 100) { live++; } ~K() { live--; } };
int K::live = 0;
template <class T, int N> int tm(T (&a)[N]) { T c[N]; for (int i = 0; i < N; i++) c[i] = a[i]; auto f = [c](auto x) { int s = 0; for (int i = 0; i < N; i++) s += c[i] * x; return s; }; c[0] = 77; return f(2) + (int)sizeof(c); }
struct W { int base; int m(int k) { int w[3] = { k, k + 1, k + 2 }; auto f = [=, this]() mutable { w[1] += base; return w[0] + w[1] + w[2]; }; w[0] = 1000; return f() + f(); } };
int main() {
  const char cs[] = "const"; int a[3] = { 1, 2, 3 }; const char *names[2] = { "x", "yy" };
  auto f = [cs, a, names]() { auto g = [=]() { return a[2] + cs[1] + (int)sizeof(a) + names[1][0]; }; return g(); };
  a[2] = 50; names[1] = "z";
  printf("%d %d\n", f(), (int)sizeof(f));
  printf("%d\n", tm(a));
  W w{ 5 }; printf("%d\n", w.m(10));
  std::function<int()> sf = [a] { return a[0] + a[1] + a[2]; }; a[0] = 9; printf("%d\n", sf());
  auto g = [a]() mutable { for (int &x : a) x++; return a[0]; }; printf("%d %d %d\n", g(), g(), a[0]);
  constexpr int ca[2] = { 4, 5 }; auto h = [ca] { return ca[1]; }; printf("%d\n", h());
  { K ks[2] = { K(1), K(2) }; auto q = [ks] { return ks[0].v + ks[1].v; }; ks[0].v = 9; printf("%d %d\n", q(), K::live); }
  printf("%d\n", K::live);
  return 0;
}
