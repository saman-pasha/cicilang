extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
template <class T> T ap(T (*f)(T), T t) { return f(t); } template <class R, class... A> R cal(R (*f)(A...), A... a) { return f(a...); } template <int (*F)(long)> int nt() { return F(3); } template <class T> struct B { T (*f)(T); B(T (*x)(T)) : f(x) {} };
int main() { B<int> b(g); B<double> c{g}; printf("%d %d %d %d %g\n", ap(g, 3), cal<int, long>(g, 4), nt<g>(), b.f(3), c.f(5)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
