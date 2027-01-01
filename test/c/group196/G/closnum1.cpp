// a closure's $_N is the order in which the code first names it (G13, 1.6.196): calls, typeid, instances, conversions, a for's step after its body
#include <cstdio>
#include <typeinfo>
#include <functional>
#include <utility>
template <class F> const char *nm(F) { return typeid(F).name(); }
template <class F> const char *nm2(const char *s, F) { std::printf("[%s] ", s); return typeid(F).name(); }
struct O { template <class F> void m(F) { std::printf("%s\n", typeid(F).name()); } void k(); };
void O::k() { auto a = [] { return 1; }; auto b = [] { return 2; }; int n = b() * a(); std::printf("%d %s %s\n", n, typeid(a).name(), typeid(b).name()); }
static const char *three() {
  auto a = [] { return 1; }; auto b = [&] { return a() + 1; }; auto c = [&] { return b() + 1; };
  int r = c(); std::printf("%d %s %s %s\n", r, typeid(b).name(), typeid(a).name(), typeid(c).name());
  return "";
}
void args() { std::puts(nm2(nm([] { return 1; }), [] { return 2; })); }
void loops() {
  auto cond = [](int i) { return i < 2; }; auto step = [](int &i) { i++; }; auto body = [](int i) { std::printf("%d;", i); };
  for (int i = 0; cond(i); step(i)) body(i);
  std::printf("%s %s %s\n", typeid(step).name(), typeid(body).name(), typeid(cond).name());
}
void conv() {
  auto a = [] { return 1; }; auto b = [] { return 2; }; auto c = [] { return 3; };
  std::function<int()> f = c; int (*p)() = b; int na = a(); O o; o.m([] {});
  std::printf("%d %d %s %s %s\n", f() + na, p(), typeid(a).name(), typeid(b).name(), typeid(c).name());
}
void shadow() {
  auto a = [] { return 1; };
  { auto a = [] { return 2; }; std::printf("%d ", a()); auto z = [q = [] { return 5; }] { return q(); }; std::printf("%d %s ", z(), typeid(z).name()); }
  auto d = std::move(a); std::printf("%d %s\n", d(), typeid(a).name());
}
static const char *s1() { return nm([] { return 1; }); }
static const char *s2() { return nm([] { return 2; }); }
void order() {
  auto a = [] { return 5; }; auto b = [](int x) { return x; }; auto c = [&] { return a() + b(1); };
  std::printf("%s %s %s\n", nm(c), nm(b), nm(a)); std::printf("%s %s\n", s2(), s1());
}
int main() { order(); O().k(); three(); args(); loops(); conv(); shadow(); }
