// ... an object of the class inside the list is its copy, and a plain struct's list (1.6.196)
#include <cstdio>
#include <string>
struct S { int a, b; int f() const { return a; } };
struct P { int a, b; };
struct V { std::string s; int n; };
struct Z { std::string s; int n = 7; };
struct K { P p, q, r; K(int k) : p({ k, 4 }), q{ k }, r({ .b = k }) {} };
struct A { S s; V v; P p; Z z; A(const S &t, const V &w, const P &q) : s({ t }), v({ w }), p({ q }), z({ "q" }) {} A(const V &w) : s{ 1 }, v{ w }, p{ 2 }, z({}) {} A() : s({}), v({ "r" }), p({}), z{ "t", 3 } {} };
struct B : V { B() : V({ "b", 2 }) {} B(const V &v) : V({ v }) {} B(int) : V{ "c" } {} };
int main() { S s{ 3, 4 }; V v{ "vv", 5 }; P p{ 6, 7 }; A a(s, v, p), b(v), c; std::printf("%d %s %d %d %s %d\n", a.s.b, a.v.s.c_str(), a.v.n, a.p.b, a.z.s.c_str(), a.z.n);
  std::printf("%d %d %s %d %d %s %d\n", b.s.a, b.s.b, b.v.s.c_str(), b.p.a, b.p.b, b.z.s.c_str(), b.z.n); std::printf("%d %s %d %d %s %d\n", c.s.b, c.v.s.c_str(), c.v.n, c.p.a, c.z.s.c_str(), c.z.n);
  K k(8); std::printf("%d %d %d %d %d\n", k.p.a, k.p.b, k.q.a, k.q.b, k.r.b);
  B d, e(v), f(1); std::printf("%s %d %s %d %s %d\n", d.s.c_str(), d.n, e.s.c_str(), e.n, f.s.c_str(), f.n); }
