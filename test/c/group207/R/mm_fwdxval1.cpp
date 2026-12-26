extern "C" int printf(const char *, ...);
#include <utility>
#include <optional>
#include <vector>
#include <map>
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } S &operator=(const S &o) { v = o.v; printf("=%d ", v); return *this; } S &operator=(S &&o) { v = o.v; printf("<%d ", v); return *this; } ~S() { printf("~%d ", v); } };
struct P { S a; int k; }; P mk(int x) { return P{S(x), 1}; } void line(const char *w) { printf("%s\n", w); }
template <class U> S fw(U &&u) { return S(std::forward<U>(u)); } template <class U> int kd(U &&) { return 1; } template <class U> int kd(U &) { return 2; }
struct Bx { S s; template <class U> Bx(U &&u, int) : s(std::forward<U>(u)) {} template <class U> void put(U &&u) { s = std::forward<U>(u); } };
int main() {
  { S a = fw(mk(1).a); line("1"); } { P p = mk(2); S a = fw(static_cast<P &&>(p).a); line("2"); } { P p = mk(2); S a = fw(p.a); line("3"); }
  { Bx b(mk(3).a, 1); line("4"); b.put(mk(4).a); line("5"); } { std::optional<S> o; o = mk(5).a; line("6"); o = mk(6).a; line("7"); std::optional<S> q(mk(7).a); line("8"); o.emplace(mk(8).a); line("9"); }
  { std::vector<S> v; v.push_back(mk(1).a); line("A"); v.emplace_back(mk(2).a); line("B"); } { std::map<int, S> m; m.emplace(1, mk(3).a); line("C"); m.insert({2, mk(4).a}); line("D"); auto p = std::make_pair(mk(5).a, 1); line("E"); }
  printf("%d%d\n", kd(mk(1).a), kd(mk(2).k)); { auto l = [](auto &&x) { return S(static_cast<decltype(x)>(x)); }; S a = l(mk(3).a); line("F"); } { S a = std::exchange(*new S(1), mk(2).a); line("G"); }
}
