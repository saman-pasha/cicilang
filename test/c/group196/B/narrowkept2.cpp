#include <string>
#include <vector>
#include <memory>
#include <cstdio>
struct Q { char a, b; Q(char x, char y) : a(x), b(y) {} Q(long v) : a((char)v), b(0) {} };
struct P { char c; int k; double d; float f; unsigned u; };
struct V { std::vector<int> v; std::string s; V(int n) : v{ n, 2 }, s{ "ab" } {} };
struct R { P p; Q q; const char *n; R(int i) : p{ 'a', i, 1, 2, 3 }, q{ 'a', 'b' }, n{ "x" } {} };
struct S { P p{ 65, 2, 3, 1.5, 4 }; Q q{ 5 }; int arr[2]{ 1, 2 }; std::pair<int, char> pr{ 1, 'c' }; };
struct T { short s; T(short x) : s{ x } {} T() : T{ 5 } {} };
template <class X> struct U { X x; U(X v) : x{ v } {} }; struct W { T t; U<int> u; W(short z) : t{ z }, u{ 3 } {} };
Q mk(bool b) { if (b) return { 'x', 'y' }; return Q{ 7 }; }
int g(Q q, P p = { 1, 2, 3.0, 4.0f, 5 }) { return q.a + p.k; }
constexpr int K = 100; const int L = 5; enum E { A = 3 };
int main() {
  Q a{ 'a', 'b' }; Q b = { K, L }; Q c[] = { { 'a', 'b' }, { 5 }, Q{ 'c', A } }; a = { 'q', 'r' }; a = Q{ K, 1 };
  std::printf("%d %d %d %d\n", g({ 'a', 'b' }), g(mk(true)), g(mk(false)), b.a);
  R r(4); S s; T t; W w(3); V v(6); std::unique_ptr<Q> up(new Q{ 'z', 'w' }); int z{ 2 }; std::vector<Q> m{ { 'a', 'b' }, { 'c', 'd' } }; m.push_back({ 'c', 'd' });
  std::printf("%d %d %d %d %d %zu %d %d %d\n", r.p.k, s.p.k, t.s, w.t.s, w.u.x, v.v.size(), up->a, (int)z, m.at(0).b + m.at(1).a + c[1].a); return 0; }
