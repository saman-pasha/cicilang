// lists and values for members and bases of aggregates that hold strings and vectors, in templates and in arrays (1.6.196)
#include <cstdio>
#include <string>
#include <vector>
struct S { int a, b; int f() const { return a; } };
struct V { std::string s; std::vector<int> v; int n; };
struct A { S s; V v; A(int k, const S &t) : s(t), v{ "ab", { 1, 2, k }, k } {} A(const V &w) : s{}, v(w) {} A(S &&t, V u) : s(static_cast<S &&>(t)), v(static_cast<V &&>(u)) {} };
struct B : S { V v; B(int k) : S{ k, k + 1 }, v({ "x", { k }, k }) {} B(const B &) = default; B(S t) : S(t), v{} {} };
template <class T> struct C { T t; S s; template <class... X> C(X &&...x) : t(static_cast<X &&>(x)...), s{ 1, 2 } {} };
struct D { S a[2]; S b; D() : a{ { 1, 2 }, { 3, 4 } }, b(a[1]) {} };
S mk(int k) { return { k, k }; }
struct F { S s; F(int k) : s(mk(k)) {} F() : s(S{ 4, 5 }) {} F(bool b) : s(b ? mk(1) : mk(2)) {} };
int main() { S s{ 3, 4 }; A a(5, s), b(a.v), c(S{ 7, 8 }, a.v); std::printf("%d %s %d %d %d %d\n", a.s.f(), a.v.s.c_str(), a.v.v[2], b.v.n, b.s.b, c.s.b);
  B d(6), e(d), f(s); std::printf("%d %d %s %d %d\n", d.a, d.b, e.v.s.c_str(), e.v.v[0], f.b); C<std::string> g("abc"), h(3, 'z'); std::printf("%s %s %d\n", g.t.c_str(), h.t.c_str(), h.s.b); D i; std::printf("%d %d %d %d\n", i.b.b, F(9).s.a, F().s.b, F(true).s.a); }
