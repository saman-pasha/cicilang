int g(int x); int g(long x);
template <int (*F)(long)> int nt() { return F(3); } template <int (&F)(int)> int nr() { return F(3); } template <class R, class A, R (*F)(A)> struct W { R c(A a) { return F(a); } }; template <int (*F)(long) = g> struct D { int c() { return F(4); } };
template <class T, int (*F)(T)> int ft(T t) { return F(t); }
struct H { static constexpr int (*p)(long) = g; }; constexpr int (*cp)(int) = &g;
int main() { W<int, long, g> w; D<> d; return nt<g>() - 6 + nt<&g>() - 6 + nr<g>() - 4 + w.c(2) - 4 + d.c() - 8 + ft<long, g>(5) - 10 + H::p(1) - 2 + cp(1) - 2; }
int g(int x) { return x + 1; } int g(long x) { return x * 2; }
