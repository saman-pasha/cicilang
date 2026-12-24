extern "C" int printf(const char *, ...);
namespace a { int f(int x) { return x + 1; } }
namespace b { int f(double x) { return x * 10; } }
using a::f; using b::f;
int ap(int (*p)(double), double v) { return p(v); }
namespace c { template <class T> int g(T x) { return sizeof(T) + 100; } template <class T> int k(T) { return 5; } int h(int) { return 1; } }
namespace d { int g(char *p) { return 7; } template <int N> int k(int) { return N; } template <class T, class U> int h(T, U) { return 2; } }
int more() {
  using c::g; using d::g; using c::k; using d::k; using c::h; using d::h;
  int (*p)(long) = g; int (*q)(char *) = g; int (*r)(int, char) = h; int (*s)(int) = h; int (*t)(short) = g<short>; auto u = g<char>; int (*v)(int) = k<4>;
  printf("%d %d %d %d %d %d %d\n", p(1), q(0), r(1, 'c'), s(1), t(1), u('a'), v(1)); printf("%d %d %d %d\n", g<short>(1), h<int, int>(1, 2), k<3>(1), k<long>(1));
  auto l = [](int (*f)(int)) { return f(5); }; static int (*tab[2])(int) = {h, &h}; return l(h) + tab[1](1);
}
int main() { int (*p)(double) = f; int (*q)(int) = f; int (*r)(int) = &f; int (*s)(double); s = f; printf("%d %d %d %d %d\n", p(1.5), q(3), r(4), s(2.5), ap(f, 3.5));
  printf("%d\n", more()); { using a::f; using b::f; int (*t)(double) = f; printf("%d\n", t(4.5)); } }
