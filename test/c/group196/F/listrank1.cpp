extern "C" int printf(const char *, ...);
struct A { int v; A(int v) : v(v) {} }; struct P { int x, y; }; struct Q { P p; int z; }; struct D : A { using A::A; };
int g(A) { return 1; } int g(double) { return 2; } int h(P) { return 1; } int h(int) { return 2; }
int k(A) { return 1; } int k(const char *) { return 2; } int m(int, A) { return 1; } int m(double, int) { return 2; } struct S { int f(A) { return 1; } int f(long) { return 2; } S &operator=(int) { return *this; } };
int main() { A a(3); D d(4); S s; printf("%d%d%d%d%d%d%d%d%d\n", g({7}), g({a}), g({d}), h({1, 2}), h({5}), k({"x"}), k({3}), m(1.5, {2}), s.f({3})); }
