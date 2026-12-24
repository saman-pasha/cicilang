#include <stddef.h>
#ifndef _CICILANG_STDDEF_H
#define own
#endif
extern "C" int printf(const char *, ...);
template <class R, class... A> class Fn; template <class R, class... A> class Fn<R(A...)> { struct Cb { virtual R call(A...) = 0; virtual Cb *copy() const = 0; virtual ~Cb() {} }; template <class F> struct C : Cb { F f; C(F x) : f(x) {} R call(A... a) override { return f(a...); } Cb *copy() const override { return new C(f); } }; own Cb *p; public: template <class F> Fn(F f) : p(new C<F>(f)) {} Fn(const Fn &o) : p(o.p->copy()) {} ~Fn() { delete p; } R operator()(A... a) const { return p->call(a...); } };
int apply(int (*f)(int), int v) { return f(v); }
auto adder(int n) { return [n](int x) { return x + n; }; }
struct Acc { int t = 0; auto adder2() { return [this](int x) { t += x; return t; }; } auto snap() { return [*this]() mutable { t += 100; return t; }; } int run() { auto f = [&] { return t * 2; }; return f(); } };
int main() {
  int a = 1, b = 2, arr[3] = { 4, 5, 6 }; auto f = [a, &b](int x) mutable { a += x; b += a; return a; }; printf("%d %d %d %d\n", f(10), f(1), a, b);
  auto fact = [](auto self, int n) -> int { return n < 2 ? 1 : n * self(self, n - 1); }; printf("%d\n", fact(fact, 6));
  printf("%d %d\n", apply([](int x) { return x * x; }, 7), adder(3)(4)); auto sum = [arr] { int s = 0; for (int x : arr) s += x; return s; }; arr[0] = 100; printf("%d %zu\n", sum(), sizeof(sum));
  auto g = [k = a + 5, &r = b] { r = k; return k; }; printf("%d %d\n", g(), b); Acc c; auto h = c.adder2(); h(3); h(4); auto s = c.snap(); printf("%d %d %d %d\n", c.t, s(), s(), c.run());
  Fn<int(int, int)> fn = [b](int x, int y) { return x * y + b; }; Fn<int(int, int)> fn2 = fn; printf("%d %d\n", fn(3, 4), fn2(1, 1));
  int n = 0; [&] { [&] { n++; }(); n += 2; }(); printf("%d\n", n); auto cmp = [](const auto &x, const auto &y) { return x < y; }; printf("%d %d\n", cmp(1, 2.5), cmp('b', 'a'));
  const auto mk = [](auto... xs) { return [=](auto q) { return (xs + ... + q); }; }; printf("%d\n", mk(1, 2, 3)(10)); static int st = 5; auto us = [] { return ++st; }; us(); printf("%d\n", st); constexpr auto sq = [](int x) { return x * x; }; static_assert(sq(5) == 25); int ar[sq(2)]; printf("%zu\n", sizeof ar);
}
