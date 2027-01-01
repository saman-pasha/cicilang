#include <functional>
#include <cstdio>
#include <set>
#include <vector>
#include <ranges>
#include <expected>
#include <sstream>
#include <typeinfo>
#include <string>
#include <queue>
#include <iterator>
namespace n1 {
struct Se { unsigned long p; int k; Se(int k) : p((unsigned long)this), k(k) { } Se(const Se &o) : p((unsigned long)this), k(o.k) { puts("copy"); } Se(Se &&o) : p((unsigned long)this), k(o.k) { puts("move"); } ~Se() { } bool ok() const { return p == (unsigned long)this; } };
Se mk(int k) { return Se(k); } struct F { Se operator()(int k) const { return Se(k); } static Se st(int k) { return mk(k); } };
template <class T> T gen(int k) { return mk(k); }
int go() { Se a = std::invoke(mk, 1); Se b = std::invoke(F{}, 2); auto l = [](int k) { return mk(k); }; Se c = std::invoke(l, 3); auto f = std::bind_front(mk, 4); Se d = f(); auto g = std::bind_back(mk, 5); Se e = g(); auto h = std::bind(mk, 6); Se i = h(); auto s = []<class T>(T k) static requires requires { mk(k); } { return gen<Se>(k); }; Se j = s(7); Se m = std::bind_back(s, 8)(); std::function<Se(int)> fn = mk; Se n = fn(9);
  printf("%d%d%d%d%d%d%d%d%d\n", a.ok(), b.ok(), c.ok(), d.ok(), e.ok(), i.ok(), j.ok(), m.ok(), n.ok()); return 0; }
}
namespace n2 {
int go() { std::vector<int> v{1, 2}; auto m = v | std::ranges::to<std::set>(); for (int n : m) printf("%d\n", n); return 0; }
}
namespace n4 {
struct Er { int k; };
int go() { std::expected<int, int> r = std::unexpected(3); try { (void)r.value(); } catch (const std::bad_expected_access<int> &e) { printf("%d\n", e.error()); } std::expected<int, std::string> s = std::unexpected("no"); try { (void)s.value(); } catch (std::bad_expected_access<std::string> &e) { printf("%s\n", e.error().c_str()); }
  std::expected<void, Er> t = std::unexpected(Er{ 4 }); try { t.value(); } catch (const std::bad_expected_access<void> &e) { printf("%s\n", e.what()); } try { t.value(); } catch (const std::exception &e) { printf("%s\n", e.what()); } std::stringstream ss; std::ostream &o = ss; printf("%d %d\n", typeid(o) == typeid(std::stringstream), typeid(ss) == typeid(std::ostream)); return 0; }
}
namespace n8 {
int go() { std::vector v{4, 1, 3}; std::priority_queue q(std::from_range, v); printf("%d\n", q.top()); return 0; }
}
namespace n10 {
struct Vs { int k; Vs() : k(7) { } Vs(int a, int b) : k(a * b) { } Vs(int a) : k(a) { } };
template <class T> T mk0() { return T(); } template <class T> T mk1() { return T(3); } template <class T> T mk2() { return T(4, 5); } template <class T> T mk3() { return T{}; } template <class T> T mk4() { return T{ 4, 6 }; }
template <class C> int f() { typedef std::iter_value_t<typename C::iterator> V; return mk0<V>().k * 10000 + mk1<V>().k * 1000 + mk2<V>().k * 100 + mk3<V>().k * 10 + mk4<V>().k; }
template <class C> int g(C &c) { using V = std::remove_reference_t<decltype(*c.begin())>; return mk0<V>().k + mk2<V>().k + V().k + V(2, 3).k; }
int go() { std::vector<Vs> v(2); printf("%d %d\n", f<std::vector<Vs>>(), g(v)); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n10::go());
}
