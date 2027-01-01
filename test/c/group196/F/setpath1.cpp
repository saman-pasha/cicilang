extern "C" int printf(const char *, ...);
int k(int x) { return x; } int k(long x) { return x * 10; }
namespace n { int k(int x) { return x + 100; } int k(long x) { return x + 200; } }
struct M { int (*k)(int) = &n::k; long (*z)(long) = 0; M() {} M(int) : k(n::k) {} M(long) : k(::k) { k = &::k; } int go() { k = ::k; return k(1) + n::k(2L); } };
struct N { static int k(char) { return 7; } int (*p)(long) = n::k; int (*q)(int) = ::k; int r(int (*f)(int)) { return f(1); } int s() { return r(n::k) + r(&::k); } };
int main() { M m, a(1), b(2L); N o; printf("%d %d %d %d %d %d %d\n", m.k(1), a.k(1), b.k(1), m.go(), o.p(1), o.q(1), o.s()); return 0; }
