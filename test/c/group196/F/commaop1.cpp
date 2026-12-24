#include <cstdio>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } T &operator<<(int k) { v += k; return *this; } }; enum E { a, b }; int f() { std::printf("f "); return 1; }
namespace b1 {
int run() { T x = (f(), T(3)); T y((T(1), T(4))); const T &r = (f(), T(5)); T z = (f(), x); std::printf("| %d %d %d %d\n", x.v, y.v, r.v, z.v); (T(6), T(7)).v; x << 1, x << 2; std::printf("%d\n", x.v); return 0; }
}
namespace b2 {
int operator,(E x, int y) { std::printf("op "); return x + y; } struct L { int n; L operator,(int k) const { return L{n * 10 + k}; } }; int run() { int k = (b, 5); L l = (L{1}, 2, 3); std::printf("%d %d\n", k, l.n); std::printf("%d\n", (L{7}, 8).n); return 0; }
}
namespace b3 {
struct V { int s; V &operator,(double d) { s += (int)d; return *this; } V &operator=(int k) { s = k; return *this; } }; template<class X> int g(X x) { return (x, 2.5, 3.5).s; } int run() { V v{0}; v = 1, 2.0, 3.0; std::printf("%d %d\n", v.s, g(v)); for (int i = 0; i < 2; v, 1.0, ++i) f(); std::printf("%d\n", v.s); return 0; }
}
namespace b4 {
T g(int k) { return f(), T(k); } int run() { T q = g(2); T w = (f(), g(3)); f(), g(4); std::printf("| %d %d\n", q.v, w.v); return 0; }
}
namespace b5 {
int run() { f(), T(1); T(2), f(); f(), T(1), T(2); for (int i = 0; i < 2; f(), T(i), ++i) {} std::printf("\n"); T(3); std::printf("\n"); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); return 0; }
