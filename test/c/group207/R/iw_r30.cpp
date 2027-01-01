#include <cstdio>
#include <utility>
#include <string>
#include <vector>
namespace n1 {
struct B { int bm = 0; }; int f(B) { return 3; } int go() { B b; return f(std::move(b)) - 3; }
}
namespace n2 {
struct B { int bm; }; B b; int f(B) { return 3; } int go() { B c = std::move(b); return f(std::move(b)) - 3 + c.bm; }
}
namespace n3 {
int k = 3; int f(int x) { return x; } int go() { int j = std::move(k); return f(std::move(k)) - 3 + f(std::move(j)) - 3; }
}
namespace n4 {
struct B { std::string s = "a"; }; B b; int f(B x) { return x.s.size(); } int go() { return f(std::move(b)) - 1; }
}
namespace n5 {
enum E { e0 = 2 }; E g = e0; E a[2] = {e0, e0}; int f(E x) { return x; } struct T { E e; int f2(E x) { return x; } int go() { return f2(std::move(e)); } }; int go() { T t{e0}; return f(std::move(g)) - 2 + f(std::move(a[1])) - 2 + t.go() - 2 + f(std::move(t.e)) - 2; }
}
namespace n6 {
struct B { int bm = 0; }; B b; struct T { B b; B arr[2]; }; T t; int f(B) { return 3; } int g(int, B) { return 4; } int go() { B *p = &b; return f(std::move(t.b)) - 3 + f(std::move(*p)) - 3 + g(1, std::move(t.arr[1])) - 4; }
}
namespace n7 {
struct P { int a; }; P g; P &&mv(P &p) { return static_cast<P &&>(p); } int f(P p) { return p.a; } struct Q { P p; int s(P x) { p = x; return p.a; } }; int go() { P l{3}; Q q{{1}}; return f(mv(l)) - 3 + f(mv(g)) + q.s(mv(l)) - 3 + f(static_cast<P &&>(l)) - 3; }
}
namespace n8 {
struct P { int a = 0; }; struct Q { P p; void s(P x) { p = std::move(x); } P t() && { return std::move(p); } Q &w(P x) { p = x; return *this; } }; template <class T> T pass(T t) { return t; }
int go() { P l{3}; Q q{{1}}; q.s(std::move(l)); P k = pass(std::move(l)); P m = std::move(q).t(); Q r{std::move(k)}; r.w(std::move(m)).w(std::move(r.p)); return q.p.a - 3 + k.a - 3 + m.a - 3 + r.p.a - 3; }
}
namespace n9 {
struct P { int a = 0; }; int f(P p, P q) { return p.a + q.a; } struct L { std::vector<P> v; void add(P p) { v.push_back(std::move(p)); } };
int go() { P l{3}, k{4}; L o; o.add(std::move(l)); o.add(P{5}); auto h = [](P p) { return p.a; }; return f(std::move(l), std::move(k)) - 7 + h(std::move(l)) - 3 + o.v[0].a - 3 + o.v[1].a - 5; }
}
namespace n10 {
struct P { int *p; int n; }; int f(P x) { return *x.p; } union U { int a; float b; }; int g(U u) { return u.a; } struct O { P p; P take() { return std::move(p); } }; struct C { int k; C(int x) : k(x) { } C(const C &) = default; }; int h(C c) { return c.k; } template <class T> struct W { T t; W(T x) : t(std::move(x)) { } T out() { return std::move(t); } };
int go() { int i = 3; P a{&i, 1}; U u; u.a = 4; O o{{&i, 2}}; C c(5); W<P> w(std::move(a)); P z = w.out(); return f(std::move(a)) - 3 + g(std::move(u)) - 4 + f(o.take()) - 3 + h(std::move(c)) - 5 + *z.p - 3; }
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
}
