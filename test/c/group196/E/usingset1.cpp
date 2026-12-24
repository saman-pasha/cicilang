extern "C" int printf(const char *, ...);
namespace a { int f(int) { return 1; } int g(int) { return 11; } struct S { int k; }; int h(S) { return 5; } } namespace b { int f(double) { return 2; } int g(const char *) { return 12; } int h(int) { return 6; } }
int f(const char *) { return 3; }
int m1() { using a::f; using b::f; return f(1) * 10 + f(1.5); }
int m2() { using b::f; using a::f; return f(1) * 10 + f(1.5); }
int m3() { using a::f; using b::f; using ::f; return f(1) * 100 + f(1.5) * 10 + f("x"); }
int m4() { using a::g; using b::g; return g(1) + g("x"); }
int m5() { using a::h; { using b::h; return h(3); } }
int m6() { using a::h; using b::h; return h(3) * 10 + h(a::S{1}); }
namespace c { using a::f; using b::f; int q() { return f(1) * 10 + f(2.5); } }
struct T { int r() { using a::f; using b::f; return f(1) * 10 + f(2.5); } };
template <class X> int t(X x) { using a::f; using b::f; return f(x); }
int m7() { using a::f; int s = f(1.5); using b::f; auto l = [] { return f(1) + f(2.5); }; return s * 100 + l(); }
int main() { T o; printf("%d %d %d %d %d %d %d %d %d %d %d\n", m1(), m2(), m3(), m4(), m5(), m6(), c::q(), o.r(), t(1), t(1.5), m7()); }
