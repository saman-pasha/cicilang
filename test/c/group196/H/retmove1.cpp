// a local's own name returned for another class converts as an rvalue first ([class.copy.elision]/3; 1.6.214)
#include <cstdio>
#include <memory>
#include <string>
#include <utility>
struct M { int k; M(int a) : k(a) {} M(const M &o) : k(o.k) { std::puts("copy M"); } M(M &&o) noexcept : k(o.k) { o.k = 0; std::puts("move M"); } };
struct Both { int k; Both(const M &m) : k(m.k) { std::puts("from lvalue"); } Both(M &&m) : k(m.k) { std::puts("from rvalue"); } };
struct Only { int k; Only(M &m) : k(m.k) { std::puts("from non-const lvalue"); } };
struct ByVal { M m; ByVal(M x) : m(std::move(x)) {} };
static Both b1(int a) { M m(a); return m; }
static ByVal b2(int a) { M m(a); return m; }
static Both b3(M &m) { return m; }
static std::shared_ptr<const std::string> s1() { auto p = std::make_shared<std::string>("abc"); p->push_back('d'); return p; }
struct Node { virtual ~Node() = default; virtual int v() const = 0; };
struct Lit : Node { int k; explicit Lit(int d) : k(d) {} int v() const override { return k; } };
static std::unique_ptr<Node> mk(int a) { auto n = std::make_unique<Lit>(a); return n; }
static std::shared_ptr<int> s2() { auto p = std::make_unique<int>(5); return p; }
int main() { std::printf("%d\n", b1(1).k); std::printf("%d\n", b2(2).m.k); M m(3); std::printf("%d %d\n", b3(m).k, m.k); std::printf("%s %d\n", s1()->c_str(), *s2()); std::printf("%d\n", mk(8)->v()); return 0; }
