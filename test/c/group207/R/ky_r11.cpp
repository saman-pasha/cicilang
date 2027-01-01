#include <cstdio>
#include <deque>
#include <vector>
#include <initializer_list>
#include <functional>
#include <span>
#include <algorithm>
namespace n1 {
int go() { std::deque<int> k{1}; k.insert(k.end(), {9, 8}); printf("%zu\n", k.size()); int a[2] = { 4, 5 }; k.insert(k.begin(), a, a + 2); for (int x : k) printf("%d ", x); return 0; }
}
namespace n2 {
template <class T, int N> struct A { T (&r)[N]; A(T (&a)[N]) : r(a) { } int n() { return N; } }; template <class T> struct Q { T t; int w; Q(T t) : t(t), w(1) { } Q(std::initializer_list<T> l) : t(*l.begin()), w(2) { } Q(T a, T b, T c, T d) : t(a), w(3) { } }; template <class T> struct Z { T v; Z(const T &v) : v(v) { } };
template <class... T> struct Tp { Tp(T...) { } static constexpr int n = sizeof...(T); }; template <class T> struct P2 { T a, b; }; template <class T> P2(T, T) -> P2<T>;
int go() { int a[3] = { 1, 2, 3 }; A x{ a }; Q q{ 4 }; Q q2{ 1, 2, 3, 4 }; Q q3(5); Q q4(1, 2, 3, 4); std::vector<int> v{ 1, 2 }; Z z{ v }; std::vector w{ v, v }; std::vector u{ v }; Tp t{ 1, 2.5, 'c' }; P2 p{ 3, 4 }; return x.n() + q.w * 10 + q2.w + q3.w + q4.w + z.v.size() + w.size() * 5 + u.size() + t.n + p.a; }
}
namespace n3 {
struct Btn { int n = 0; void click(int k) { n += k; } int get() const { return n; } };
int go() { Btn b; std::invoke(&Btn::click, std::ref(b), 1); printf("%d\n", b.n); std::invoke(&Btn::click, b, 2); printf("%d\n", b.n); std::invoke(&Btn::click, &b, 3); printf("%d\n", b.n); std::mem_fn(&Btn::click)(std::ref(b), 4); printf("%d\n", b.n); std::invoke(&Btn::n, std::ref(b)) = 50; printf("%d %d\n", b.n, std::invoke(&Btn::get, std::cref(b))); return 0; }
}
namespace n4 {
int go() { std::vector<int> v{7, 8}; std::span s{v}; printf("%zu\n", s.size()); std::span t(v); int a[3] = { 1, 2, 3 }; std::span u{a}; std::span w(a); printf("%zu %zu %zu\n", t.size(), u.size(), w.size()); for (int &x : s) x *= 2; printf("%d\n", v[1]); return 0; }
}
namespace n5 {
struct P { int x; int get() const { return x; } void add(int k) { x += k; } virtual int v() { return 1; } }; struct Q : P { int v() override { return 2; } };
int go() { Q q; q.x = 3; std::vector<std::reference_wrapper<P>> w{ q }; std::invoke(&P::add, w[0], 4); auto r = std::cref(q); int a = std::invoke(&P::get, r) + std::invoke(&P::x, r) + std::invoke(&P::v, std::ref(q)); auto f = std::bind(&P::add, std::ref(q), 5); f(); P p2{ q }; std::for_each(w.begin(), w.end(), std::mem_fn(&P::get)); std::is_invocable<decltype(&P::x), std::reference_wrapper<Q>> i; return a * 10 + q.x - 100 + i.value; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
}
