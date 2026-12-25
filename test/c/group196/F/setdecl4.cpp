extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
struct A { int (*f)(long); double (&h)(double); int (*a[2])(int); A(int (*x)(long) = g) : f(x), h(g), a{g, &g} {} A(double (*y)(double), int) : f{g}, h{g}, a{} { f = g; a[0] = g; a[1] = &g; } };
int main() { A a, b(g, 1), c{g, 1}; A *d = new A(g, 3); printf("%d %g %d %d %g %d %d %d\n", a.f(5), a.h(5), a.a[1](5), b.f(6), b.h(7), b.a[0](4), c.a[1](2), d->f(3)); delete d; }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
