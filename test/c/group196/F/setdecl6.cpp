extern "C" int printf(const char *, ...);
int g(int x); int g(long x); double g(double x);
struct A { int m(int (*f)(int)) { return f(1); } int m(int (*f)(long), int) { return f(2); } int operator()(int (*f)(long)) { return f(3); } int operator[](int (*f)(int)) { return f(4); } A &operator<<(int (*f)(long)) { printf("%d\n", f(5)); return *this; } static int st(double (*f)(double)) { return f(6); } };
int main() { A a; a << g << &g; printf("%d %d %d %d %d\n", a.m(g), a.m(g, 1), a(g), a[g], A::st(g)); }
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
