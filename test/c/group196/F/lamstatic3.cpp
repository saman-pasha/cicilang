#include <cstdio>
struct Q { int v; Q(int x) : v(x) {} ~Q() { std::printf("~Q%d ", v); } };
int f(int a) { static int n = 1; static Q q(4); static const int k = 6; struct L { int m; int g() { return ++n + m; } static int h() { return n + q.v; } L(int x) : m(x) { n += 10; } ~L() { n--; } int c() const { return k; } struct In { int z() { return n; } }; }; L l(a); int r = l.g() + L::h() + l.c(); L::In in; return r + in.z(); }
template <class T> T g(T x) { static T s; struct A { T up(T y) { s += y; return s; } }; A a; return a.up(x) + a.up(x); }
struct B { int n = 5; }; int h() { static int n = 100; struct D : B { int g() { return n; } }; struct E { int n = 2; int g() { return n; } int o(int n) { return n; } }; return D().g() * 100 + E().g() * 10 + E().o(3); }
int two() { int s = 0; { static int n = 1; struct L { int g() { return n++; } }; s += L().g(); s += L().g(); } { static int n = 1; struct L { int g() { return n++; } }; s += L().g(); } { static int n = 1; auto l = [] { return n++; }; s += l(); } { static int n = 1; auto l = [] { return n++; }; s += 10 * l(); l(); s += 100 * l(); } return s; }
int main() { std::printf("%d %d\n", f(2), f(3)); std::printf("%d %d\n", g(2), (int)g(1.5)); std::printf("%d %d %d\n", h(), two(), two()); return 0; }
