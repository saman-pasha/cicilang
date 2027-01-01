#include <cstdio>
struct A { int v; A(int x) : v(x) { std::printf("i "); } A(const A &o) : v(o.v) { std::printf("c "); } }; struct Cv { int k; operator A() const { return A(k + 1); } };
namespace b1 {
int run() { Cv c{9}; std::printf("%d\n", A(c).v); return 0; }
}
namespace b2 {
int run() { Cv c{9}; std::printf("%d\n", static_cast<A>(c).v); return 0; }
}
namespace b3 {
int run() { Cv c{9}; std::printf("%d\n", ((A)c).v); return 0; }
}
namespace b4 {
int run() { Cv c{9}; A x = A(c); A y = (A)c; A z(static_cast<A>(c)); std::printf("%d\n", x.v + y.v + z.v); return 0; }
}
namespace b5 {
int run() { Cv c{9}; std::printf("%d\n", A{c}.v); return 0; }
}
namespace b6 {
struct X { int v; explicit X(int x) : v(x) {} explicit X(const char *) : v(7) {} X(double d) : v(8) {} }; int run() { int i = 4; std::printf("%d %d %d %d %d\n", static_cast<X>(i).v, ((X)5).v, X("q").v, static_cast<X>("r").v, static_cast<X>(2.5).v); X a = 1; X b(1); std::printf("%d %d\n", a.v, b.v); return 0; }
}
namespace b7 {
struct X { int v; explicit X(int x) : v(x) {} explicit X(const char *) : v(7) {} }; int run() { int i = 4; std::printf("%d %d %d %d\n", static_cast<X>(i).v, ((X)5).v, X("q").v, static_cast<X>("r").v); X *p = new X("a"); std::printf("%d\n", p->v); delete p; return 0; }
}
namespace b8 {
struct X { int v; explicit X(int x) : v(x) {} explicit operator int() const { return v; } explicit operator bool() const { return v > 3; } }; int run() { X x(4); int k = (int)x; int m = static_cast<int>(x); int n(x); int q{x}; std::printf("%d %d %d %d %d\n", k, m, n, q, x ? 1 : 2); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); b6::run(); b7::run(); b8::run(); return 0; }
