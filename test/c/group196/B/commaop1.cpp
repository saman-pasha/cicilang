/* the program's own comma operator (1.6.196) */
extern "C" int printf(const char *, ...);
struct A { int v; }; struct B { int v; };
A operator,(A a, B b) { return A{a.v + b.v}; }
template <class T> struct W { T t; };
template <class T, class U> W<T> operator,(W<T> a, W<U> b) { return W<T>{(T)(a.t + b.t)}; }
struct L { int s; L &operator,(int x) { s = s * 10 + x; return *this; } L &operator=(int x) { s = x; return *this; } };
enum class E { x, y };
int operator,(E, int k) { return k * 2; }
namespace n { struct Q { int v; }; int operator,(int a, Q q) { return a * 100 + q.v; } }
template <class T> int gen(T a, B b) { return (a, b).v; }
template <class... Ts> int fl(L l, Ts... ts) { return (l, ..., ts).s; }
template <class... Ts> int pr(Ts... ts) { return (printf("<%d>", ts), ...); }
template <class... Ts> int fr(Ts... ts) { return (ts, ...).v; }
struct R { int v; }; R operator,(R a, R b) { return R{a.v - b.v}; }
int main() {
  A a{1}; B b{2}; W<int> w{3}; W<double> d{4.5}; printf("%d %d\n", (a, b).v, (w, d).t);
  L l{0}; l = 1, 2, 3; printf("%d\n", l.s); l = 1, (2, 3); printf("%d\n", l.s);
  E e = E::x; int k1 = 21; printf("%d\n", (e, k1)); n::Q q{7}; printf("%d\n", (3, q));
  printf("%d\n", gen(a, b));
  for (int k = 0, j = 5; k < j; k++, j--) printf("%d%d ", k, j);
  printf("%d\n", (b, a).v); int z = 0; ((void)a, (void)b); (void)(z = 1, w, 3); printf("%d\n", z);
  printf("%d\n", fl(L{0}, 4, 5, 6)); printf("%d\n", pr(1, 2, 3)); printf("%d %d\n", fr(R{1}, R{2}, R{4}), (R{1}, R{2}, R{4}).v);
}
