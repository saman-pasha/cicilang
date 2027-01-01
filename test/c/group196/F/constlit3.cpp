typedef const int CI; typedef unsigned char uc; typedef const uc cuc;
int f(const int a) { return a; } int g(CI a, cuc b, const uc c) { return a + b + c; }
struct S { int v; S(const int a) : v(a) {} int m(CI q) { return v + q; } static int s(const short k) { return k; } };
template <class T> int t(const T a, const int b) { return b; }
int (*fp)(const int) = f;
int main() { f(1e20); g(1e20, 1000, 1000.5); S s(3.5); s.m(2.5); S::s(100000); S::s(1e9); t(1, 3.5); fp(4.5); auto l = [](const int z) { return z; }; l(6.5); return 0; }
