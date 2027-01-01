extern "C" int printf(const char *, ...);
#include <utility>
#include <string>
#include <tuple>
#include <memory>
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() {} }; void line(const char *w) { printf("%s\n", w); }
S gs(7); struct R { S &r; S a; static S st; const S c; S ar[2]; int k : 5; }; S R::st(8); R mk(int x) { return R{gs, S(x), S(x + 1), {S(x + 2), S(x + 3)}, 3}; }
struct N { R r; std::pair<S, int> q; }; N nn() { return N{mk(1), {S(5), 2}}; }
template <class U> int kd(U &&) { return 1; } template <class U> int kd(U &) { return 2; } template <class U> int kd(const U &&) { return 3; } template <class U> int kd(const U &) { return 4; }
template <class U> constexpr int cat(U &&) { return std::is_lvalue_reference_v<U> * 2 + std::is_const_v<std::remove_reference_t<U>>; }
template <class... U> int cats(U &&...u) { return (0 + ... + cat(std::forward<U>(u))) + sizeof...(U) * 10; } template <class U> S tk(U &&u) { return S(std::forward<U>(u)); }
template <class T, class F> auto ap(F f, T &&t) { return f(std::forward<T>(t)); }
int main() { R l = mk(1); const R cl = mk(2); line("a");
  printf("%d%d%d%d%d%d ", kd(mk(1).r), kd(mk(1).a), kd(mk(1).st), kd(mk(1).c), kd(mk(1).ar[1]), kd(nn().r.a)); line("b"); printf("%d%d%d%d%d%d ", kd(l.r), kd(l.a), kd(l.st), kd(l.c), kd(l.ar[1]), kd(nn().q.first)); line("c");
  printf("%d%d%d%d%d ", kd(cl.r), kd(cl.a), kd(std::move(cl).a), kd(std::move(l).a), kd(std::move(l).r)); line("d"); printf("%d%d%d ", cat(mk(1).r), cat(mk(1).a), cat(mk(1).c)); printf("%d %d ", cats(mk(1).a, l.a, mk(1).r, mk(1).c), cats(mk(1).k)); line("e");
  S t1 = tk(mk(3).a), t2 = tk(mk(3).r), t3 = tk(nn().q.first), t4 = tk(mk(4).c), t5 = tk(mk(4).ar[0]); line("f"); S t6(std::move(l).r), t7 = std::move(l).r; line("f2"); auto g = [](auto &&x) { return cat(std::forward<decltype(x)>(x)); }; printf("%d%d ", ap(g, mk(1).a), g(mk(1).r)); line("g");
  auto &&x = mk(1).a; S &&y = mk(2).a; const auto &z = mk(3).a; printf("%d%d%d ", kd(x), kd(y), kd(z)); line("h"); auto tp = std::make_tuple(mk(1).a, l.a); line("i"); auto ft = std::forward_as_tuple(l.a, mk(1).r); printf("%d ", std::is_same_v<decltype(ft), std::tuple<S &, S &>>); line("j");
  auto u = std::make_unique<S>(mk(6).a); line("k"); std::pair<S, S> pp(mk(1).a, mk(2).r); line("l"); std::string s = std::pair<std::string, int>("abc", 1).first + "d"; printf("%s ", s.c_str()); line("m"); }
