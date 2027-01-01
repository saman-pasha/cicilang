// CONSTRUCTORS WITH AN ELLIPSIS (1.6.155; [dcl.fct]/3): W(...) and X(int, ...) take as many arguments as their named
// parameters ask and more, va_arg reads them, a base's and a new-expression's construction among them
#include <cstdio>
#include <cstdarg>
struct W { int n; W(...) : n(7) {} };
struct X { int s; X(int c, ...) : s(0) { va_list ap; va_start(ap, c); for (int i = 0; i < c; i++) s += va_arg(ap, int); va_end(ap); } };
struct V { double d; V(const char *f, ...) : d(0) { va_list ap; va_start(ap, f); for (const char *p = f; *p; p++) d += *p == 'i' ? va_arg(ap, int) : va_arg(ap, double); va_end(ap); } };
struct B { int k; B(int a, ...) : k(a) {} };
struct D : B { D() : B(4, 5, 6) {} };
int main() {
    W a; W b(1, 2.0); X x(3, 10, 20, 30); X y(0);
    V v("idi", 1, 2.5f, 3); D d; V *p = new V("d", 0.25);
    std::printf("%d %d %d %d\n", a.n, b.n, x.s, y.s);
    std::printf("%g %d %g\n", v.d, d.k, p->d);
    delete p;
    return 0;
}
