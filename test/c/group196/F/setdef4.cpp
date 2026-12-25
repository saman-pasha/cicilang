extern "C" int printf(const char *, ...);
int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
int s(int (*f)(long) = g) { return f(5); } int s1(int (&f)(int) = g) { return f(5); } struct A { int s(int (*f)(long) = &g) { return f(5); } };
int main() { A a; printf("%d %d %d\n", s(), a.s(), s1()); }
