extern "C" int printf(const char *, ...);
namespace n { int f(int x) { return x + 1; } } int g(int x) { return x * 2; } int ap(int (*p)(int), int v) { return p(v); }
int main() { int f = 5, g = 3; int (*p)(int) = n::f; int (*q)(int) = &n::f; int (*r)(int) = ::g; int (*s)(int) = &::g; p = ::g; p = n::f; printf("%d %d %d %d %d %d\n", p(f), q(g), r(f), s(g), ap(n::f, 4), ap(&::g, 4) + n::f(1)); }
