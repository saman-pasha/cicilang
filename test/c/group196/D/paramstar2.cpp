extern "C" int printf(const char *, ...);
struct T { int v; T(int a = 1) : v(a) { } T(T a, int b) : v(a.v + b) { } };
int main() { int k = 4, *p = &k; T x(T(), *p); T y(T(2), *p); int z(*p); printf("%d %d %d\n", x.v, y.v, z); return 0; }
