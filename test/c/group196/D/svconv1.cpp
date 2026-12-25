#include <cstdio>
#include <string>
#include <string_view>
#include <vector>
#include <functional>
size_t a1(const std::string_view v) { return v.size(); } size_t a2(const std::string_view &v) { return v.size(); } size_t a3(std::string_view v, std::string_view w = "dflt") { return v.size() * 10 + w.size(); } int a4(std::string::size_type n) { return (int)n; }
struct T { std::string_view n; explicit T(std::string_view v) : n(v) {} size_t m(std::string_view v) const { return v.size() + n.size(); } static size_t s(std::string_view v) { return v.size(); } bool operator==(std::string_view v) const { return n == v; } };
std::string_view r(const std::string &s) { return s; } template <class X> size_t t(X x, std::string_view v) { return x + v.size(); } std::string_view pick(bool b, const std::string &x, std::string_view y) { return b ? std::string_view(x) : y; }
int main() { std::string q = "abc"; const std::string cq = "abcd"; printf("%zu %zu %zu %zu %zu %d\n", a1(q), a2(q), a1(cq), a3(q), a3(q, cq), a4(q.size())); T t1(q); printf("%zu %zu %d %zu %zu\n", t1.m(cq), T::s(q), t1 == q, r(cq).size(), t(1, q)); std::string_view v = q, w(cq), x{q}; v = cq; printf("%zu %zu %zu %zu\n", v.size(), w.size(), x.size(), pick(true, q, cq).size()); std::vector<std::string_view> vs{q, cq}; vs.push_back(q); vs.emplace_back(cq); size_t n = 0; for (auto s : vs) n += s.size(); std::function<size_t(std::string_view)> f = a1; printf("%zu %zu\n", n, f(q)); size_t (*fp)(std::string_view) = T::s; printf("%zu %zu\n", fp(q), std::string_view(q).find("bc")); }
