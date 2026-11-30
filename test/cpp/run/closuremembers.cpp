// members whose type is a closure or a class with operator(), called through an object and a pointer (1.6.72)
#include <cstdio>
auto lam = [](int x) { return x + 1; };
auto two = [](int a, int b) { return a * b; };
struct S { decltype(lam) f; decltype(two) t; int k; };
S s{lam, two, 4};                           // a global of a plain struct that holds closures
struct F { int operator()(int v) const { return v * 10; } };
struct G { F fo; int (*fp)(int); };
int inc(int v) { return v + 100; }
int main() {
  S l{lam, two, 5};
  S *p = &l;
  G g{F{}, inc};
  G *q = &g;
  std::printf("%d %d %d %d %d\n", s.f(1), s.t(2, 3), p->f(7), p->t(s.k, l.k), s.f(s.t(1, 2)));
  std::printf("%d %d %d %d\n", g.fo(2), q->fo(3), g.fp(1), q->fp(2));
  auto loc = [](int x) { return x + 2; };
  struct T { decltype(loc) f; int k; };     // a local struct whose member's type is a local closure's
  T t{loc, 2};
  auto c = [k = 3](int x) { return x + k; };
  struct V { decltype(c) g; } v{c};
  std::printf("%d %d %d\n", t.f(1), t.k, v.g(1));
  return 0;
}
