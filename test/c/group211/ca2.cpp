extern "C" int printf(const char *, ...);
struct T { int a; T(int v) : a(v) { } int get() const { return a; } }; struct F { int v; int operator()(int a) const { return a * v; } }; int g(int a) { return a + 7; }
namespace n { T make(int v) { return T(v); } template <class U> T mk(U u) { return T((int) u); } int v(int a) { return a; } int c(int a) { return a; } int c(int a, int b) { return a - b; } int (*fp)(int) = g; F f = { 5 }; auto dbl = [](int a) { return a * 2; }; int (&r)(int) = c; }
int main() {
  T make = n::make(4); T mk = n::mk(5.5); const T &w = n::mk('a'); const T &x = n::make(6); int v = n::v(n::v(3) + 1); static int k = n::v(9); printf("%d %d %d %d %d %d\n", make.get(), mk.get(), w.get(), x.a, v, k);
  int fp = n::fp(3); int f = n::f(3); int dbl = n::dbl(4); int c = n::c(n::c(9, 2)); int r = n::r(8); int s = (n::c)(6); printf("%d %d %d %d %d %d\n", fp, f, dbl, c, r, s);
}
