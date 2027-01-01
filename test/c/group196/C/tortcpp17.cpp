// ranges of our own: views by pipes, generators by lambdas, optional
extern "C" int printf(const char *, ...);
template <class T> class Opt { union { T v_; char none_; }; bool has_; public: constexpr Opt() : none_(0), has_(false) {} constexpr Opt(T v) : v_(v), has_(true) {} constexpr explicit operator bool() const { return has_; } constexpr const T &operator*() const { return v_; } constexpr T value_or(T d) const { return has_ ? v_ : d; } };
template <class G> struct Gen { G g; template <class F> void each(F f) { while (auto x = g()) f(*x); } };
template <class G> Gen(G) -> Gen<G>;
template <class F> struct Pipe { F f; }; template <class F> Pipe(F) -> Pipe<F>; template <class G, class F> auto operator|(Gen<G> g, Pipe<F> p) { return p.f(g); }
constexpr auto iota = [](int a) { return Gen{[a]() mutable -> Opt<int> { return a++; }}; };
constexpr auto filter = [](auto pred) { return Pipe{[pred](auto g) { return Gen{[g, pred]() mutable -> decltype(g.g()) { for (;;) { auto x = g.g(); if (!x || pred(*x)) return x; } }}; }}; };
constexpr auto map = [](auto fn) { return Pipe{[fn](auto g) { return Gen{[g, fn]() mutable -> Opt<decltype(fn(*g.g()))> { auto x = g.g(); if (!x) return {}; return fn(*x); }}; }}; };
constexpr auto take = [](int n) { return Pipe{[n](auto g) { return Gen{[g, n]() mutable -> decltype(g.g()) { if (n-- <= 0) return {}; return g.g(); }}; }}; };
int main() {
  (iota(1) | filter([](int v) { return v % 3 == 0; }) | map([](int v) { return v * v; }) | take(4)).each([](int x) { printf("%d ", x); }); printf("\n");
  constexpr Opt<int> none, some = 4; static_assert(!none && *some == 4); printf("%d %d\n", none.value_or(7), some.value_or(7));
  double s = 0; (iota(0) | map([](int i) { return i / 2.0; }) | take(5)).each([&](double d) { s += d; }); printf("%g\n", s);
}
