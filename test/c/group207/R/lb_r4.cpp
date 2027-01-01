#include <functional>
#include <cstdio>
namespace n1 {
struct Se { unsigned long p; int k; Se(int k) : p((unsigned long)this), k(k) { } Se(const Se &o) : p((unsigned long)this), k(o.k) { puts("copy"); } Se(Se &&o) : p((unsigned long)this), k(o.k) { puts("move"); } ~Se() { } bool ok() const { return p == (unsigned long)this; } };
Se mk(int k) { return Se(k); } struct F { Se operator()(int k) const { return Se(k); } static Se st(int k) { return mk(k); } };
template <class T> T gen(int k) { return mk(k); }
int go() { Se a = std::invoke(mk, 1); Se b = std::invoke(F{}, 2); auto l = [](int k) { return mk(k); }; Se c = std::invoke(l, 3); auto f = std::bind_front(mk, 4); Se d = f(); auto g = std::bind_back(mk, 5); Se e = g(); auto h = std::bind(mk, 6); Se i = h(); auto s = []<class T>(T k) static requires requires { mk(k); } { return gen<Se>(k); }; Se j = s(7); Se m = std::bind_back(s, 8)(); std::function<Se(int)> fn = mk; Se n = fn(9);
  printf("%d%d%d%d%d%d%d%d%d\n", a.ok(), b.ok(), c.ok(), d.ok(), e.ok(), i.ok(), j.ok(), m.ok(), n.ok()); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
}
