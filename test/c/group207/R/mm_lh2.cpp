extern "C" int printf(const char *, ...);
int f(int t, int u, int v, int z) { struct L { typedef signed char t; using u = short; enum { v = 3, k }; struct z { int q; z(int a) : q(a) {} }; int g() { return t(2) + u(3) + v + z(4).q; } }; return L().g() + t + u + v + z; }
int main() { printf("%d\n", f(100, 200, 300, 400)); }
