// a braced value of the class or of a derived one converts as the value ([over.best.ics.general]/4; 1.6.214)
extern "C" int printf(const char *, ...);
struct A { int v; A(int v) : v(v) {} }; struct D : A { using A::A; }; struct P { int x; }; struct Q : P {};
int a(A &&) { return 1; } int a(const D &) { return 2; } int b(const A &) { return 1; } int b(const D &) { return 2; } int c(A) { return 1; } int c(D) { return 2; } int d(const A &) { return 1; } int d(D &&) { return 2; } int e(P &&) { return 1; } int e(const Q &) { return 2; } int f(A) { return 1; } int f(int) { return 2; } int g(const A &) { return 1; } int g(A &&) { return 2; }
struct B { B(A) {} B(const char *) {} }; int h(B) { return 1; } int h(A) { return 2; } int k(const A &) { return 1; } int k(B) { return 2; }
int main() { A x(1); D y(2); Q q; q.x = 1; printf("%d %d%d %d%d %d%d %d %d%d %d%d %d%d%d%d\n", a({y}), b({y}), b({x}), c({y}), c({x}), d({y}), d({D(3)}), e({q}), f({x}), f({4}), g({x}), g({A(5)}), h({x}), h({"x"}), k({x}), k({y})); }
