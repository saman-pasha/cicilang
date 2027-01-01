extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
int main() { auto p = static_cast<int (*)(long)>(g); auto q = (int (*)(int))g; auto &r = static_cast<double (&)(double)>(g); using FP = int (*)(long); auto s = FP(g); auto t = (FP)&g; printf("%d %d %g %d %d\n", p(3), q(3), r(3), s(3), t(4)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
