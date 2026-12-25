// an object copied from its own class where the one constructor takes a class with none (1.6.214)
#include <cstdio>
struct P { int a; int f() const { return a; } };
struct Q { P p; Q(const P &x) : p(x) {} ~Q() { std::puts("gone"); } };
struct R : Q { R(const P &x) : Q(x) {} };
int main() { P x = {3}; Q a(x); Q b = a; Q c(b); R r(x); Q s = r; std::printf("%d %d %d\n", b.p.a, c.p.f(), s.p.a); return 0; }
