extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
typedef int F(long); F *a() { return g; } F &b() { return g; } auto c() -> int (*)(int) { return &g; } auto l = []() -> F * { return g; }; F *(*pp)() = a; F *d() { return (g); }
int main() { printf("%d %d %d %d %d %d\n", a()(1), b()(2), c()(3), l()(4), pp()(5), d()(6)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
