extern "C" int printf(const char *, ...);
struct Fr { int v; Fr(int x) : v(x) {} Fr(const Fr &o) : v(o.v + 1) {} auto by() { return [*this](int k) { return v + k; }; } auto rf() { return [this, m = v * 2]() mutable { m++; v += m; return v; }; } int sum(int n) { auto f = [&, n](auto self, int i) -> int { return i > n ? 0 : i + v + self(self, i + 1); }; return f(f, 1); } };
template <class F> struct Def { F f; ~Def() { f(); } }; template <class F> Def(F) -> Def<F>;
int run(int (*f)(int), int x) { return f(x); } template <class F> int twice(F &&f, int x) { return f(f(x)); }
template <class... A> auto bindall(A... a) { return [a...](auto... b) { return (a + ... + 0) * (b + ... + 0); }; }
struct Vis { template <class... Fs> struct Ov : Fs... { using Fs::operator()...; }; }; template <class... Fs> struct Ovl : Fs... { using Fs::operator()...; }; template <class... Fs> Ovl(Fs...) -> Ovl<Fs...>;
int main() {
  int a = 1, b = 2; auto l1 = [=] { return a + b; }; auto l2 = [&] { a += 10; return a; }; auto l3 = [a, &b](int x) mutable { a += x; b += a; return a; }; printf("%d %d %d %d %d\n", l1(), l2(), l3(5), a, b); printf("%d %d\n", l3(1), b);
  Fr f(3); auto g = f.by(); f.v = 100; printf("%d %d\n", g(1), f.v); auto h = f.rf(); int h1 = h(), h2 = h(); printf("%d %d %d\n", h1, h2, f.v); f.v = 1; printf("%d\n", f.sum(4));
  printf("%d %d\n", run([](int x) { return x * x; }, 7), run(+[](int x) { return -x; }, 7)); printf("%d\n", twice([k = 3](int x) { return x * k; }, 2));
  { Def d{[&] { printf("bye %d\n", a); }}; a = 77; printf("hi\n"); } printf("%d\n", bindall(1, 2, 3)(4, 5));
  Ovl o{[](int) { return 1; }, [](double) { return 2; }, [](const char *) { return 3; }}; printf("%d %d %d\n", o(1), o(1.0), o("x"));
  auto gen = []<class T>(T x, T y) { return x < y ? x : y; }; printf("%d %g\n", gen(3, 2), gen(1.5, 2.5)); auto fact = [](auto self, int n) -> long { return n < 2 ? 1 : n * self(self, n - 1); }; printf("%ld\n", fact(fact, 10));
  int arr[3] = {3, 1, 2}; auto sortit = [&arr](auto cmp) { for (int i = 0; i < 3; i++) for (int j = i + 1; j < 3; j++) if (cmp(arr[j], arr[i])) { int t = arr[i]; arr[i] = arr[j]; arr[j] = t; } }; sortit([](int x, int y) { return x < y; }); printf("%d%d%d\n", arr[0], arr[1], arr[2]); sortit([](int x, int y) { return x > y; }); printf("%d%d%d\n", arr[0], arr[1], arr[2]);
  static int st = 5; auto us = [] { return ++st; }; us(); printf("%d\n", us()); struct PQ { int p, q; }; auto mk = [](int n) { return PQ{n, n * 2}; }; auto [x, y] = mk(4); auto lb = [x = x, &z = y] { z++; return x + z; }; printf("%d %d %d\n", x, lb(), y);
}
