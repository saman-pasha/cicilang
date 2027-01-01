#include <string>
#include <functional>
#include <memory>
#include <optional>
#include <vector>
#include <algorithm>
#include <cstdio>
#include <initializer_list>
#include <atomic>
#include <filesystem>
namespace n1 {
struct St { int p; St(int k) : p(k) { } St(const St &o) : p(o.p) { } ~St() { p = 99; } int size() const { return p; } };
struct V { int n; V(const St &s) : n(s.size()) { } };
St mk() { return St(3); } int f(const V &v) { return v.n; }
int go() { return f(mk()); }
}
namespace n2 {
struct V { int n; V(const std::string &s) : n(s.size()) { } };
std::string mk() { return "abc"; } int f(V v) { return v.n; }
int go() { return f(mk()); }
}
namespace n3 {
struct V { int n; V(std::string s) : n(s.size()) { } };
std::string mk() { return "abc"; } int f(const V &v) { return v.n; } int g(V &&v) { return v.n; }
int go() { return f(mk()) * 10 + g(mk()); }
}
namespace n4 {
struct V { int n; V(const std::string &s) : n(s.size()) { } };
std::string mk() { return "abc"; } int f(const V &v) { return v.n; }
int go() { std::string s = "abcd"; return f(s) * 100 + f(std::string("ab")) * 10 + f(s + "x"); }
}
namespace n5 {
struct A { int n; int f() { return n; } int g(int k) const { return n + k; } virtual int v() { return 1; } virtual ~A() { } A(int n) : n(n) { } }; struct B : A { B(int n) : A(n) { } int v() override { return 2; } };
int go() { auto p = std::make_shared<A>(4); std::unique_ptr<A> u(new B(5)); std::optional<A> o(A(6)); std::vector<A> w{ 7, 8 }; int r = std::invoke(&A::f, p) + std::invoke(&A::g, u, 10) + std::invoke(&A::v, u) + std::invoke(&A::n, p) + std::invoke(&A::f, *p) + std::invoke(&A::n, o) + std::invoke(&A::g, w.begin(), 1);
  std::vector<std::shared_ptr<A>> s{ p, std::make_shared<B>(9) }; for (auto &x : s) r += std::mem_fn(&A::f)(x) + std::mem_fn(&A::v)(x); std::invoke(&A::n, p) = 3; auto f = std::bind(&A::f, p); r += f() * 100; return r % 251; }
}
namespace n6 {
int f(int a) { if (int p = a) return p; else if (int p = a + 1) return p - 1; else if (int q = 3; int p = q) return p; return 2; }
int g(int a) { if (int p = a - 1) switch (int p = a) { case 2: return p; default: return p + 1; } else while (int p = a) { return p + 5; } return 9; } int h(int a) { if (int p = a; p > 1) if (int p = 3) return p; else return 4; else for (int p = 0; p < 3; p++) if (p == 2) return p + 10; return 0; }
int k(int n) { int r = 0; for (int i : { 1, 2, 3 }) if (int i = n) r += i; else for (int i : { 4, 5 }) r += i; return r; }
int go() { printf("%d %d %d %d %d %d %d %d %d\n", f(0), f(4), f(-1), g(1), g(2), g(5), h(0), h(3), k(0) * 100 + k(1)); return 0; }
}
namespace n7 {
enum class E { A, B }; enum U { X, Y }; struct W { E v; operator E() const { return v; } }; struct Z { U v; operator U() const { return v; } };
int go() { W w{ E::B }; Z z{ Y }; return (z == Y) + 2 * (Y == z) + 4 * (z < X) + 8 * (z == 1); }
}
namespace n8 {
enum class E { A, B }; struct W { E v; operator E() const { return v; } };
int go() { W w{ E::B }; return (w == E::B) + 2 * (E::B == w) + 4 * (w < E::A) + 8 * (w != E::A) + 16 * (w > E::A); }
}
namespace n9 {
enum class E { A, B }; struct W { E v; operator E() const { return v; } };
int go() { W w{ E::B }, x{ E::B }; switch (w) { case E::A: return 1; case E::B: break; } return w == x; }
}
namespace n10 {
enum class E { A, B };
int go() { std::atomic<E> a{ E::B }; a = E::A; return (a == E::A) + 2 * (a != E::B) + 4 * (E::A == a.load()); }
}
namespace n11 {
struct path { int k; path(int k = 0) : k(k) { } ~path() { printf("~%d ", k); } class iterator; iterator begin() const; iterator end() const; }; class path::iterator { public: iterator() : st() { } iterator(const iterator &) = default; ~iterator() = default; iterator(int k) : st(k) { } int operator*() const { return st.k; } bool operator!=(const iterator &o) const { return st.k != o.st.k; } iterator &operator++() { st.k++; return *this; } private: path st; };
path::iterator path::begin() const { return iterator(0); } path::iterator path::end() const { return iterator(k); }
int go() { path p(2); for (int i : p) printf("%d ", i); path::iterator x = p.begin(); printf("%d\n", *x); return 0; }
}
namespace n12 {
int go() { std::filesystem::path p = "/a/b"; auto i = p.begin(); ++i; return (*i).string().size(); }
}
namespace n13 {
int go() { std::filesystem::path p = "/a/b"; std::filesystem::path::iterator i = p.begin(), e = p.end(); int n = 0; while (i != e) { n++; ++i; } return n; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
}
