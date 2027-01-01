extern "C" int printf(const char *, ...);
#include <initializer_list>
struct T { int k; T(int x) : k(x + 1) {} ~T() { printf("~%d ", k); } }; struct D : T { D() : T(8) {} }; struct U { double d; U(double x, int y = 2) : d(x * y) {} U() : d(9) {} }; struct P { int a, b; }; struct A { int a; int b = 4; int s() const { return a + b; } }; struct L { int n; L(std::initializer_list<int> l) : n((int)l.size()) {} L(int) : n(-1) {} };
int x = 3; T gt(5); D gd; int f(int a) { return a * 2; }
const T &r{x}; const U &u{2.5, 3}; const U &u0{}; const P &p{x, 2}; const A &a{x}; const L &l{x}; const T &same{gt}; const T &base{gd}; T &&rv{f(x)}; const T &lit{7}; const P &pp{};
int main() { printf("%d %g %g %d %d %d %d %d %d %d %d %d\n", r.k, u.d, u0.d, p.a, a.s(), l.n, same.k, base.k, rv.k, lit.k, pp.b, &same == &gt); static const T &s{x}; static const U &su{1.5, 4}; static const T &ss{gt}; printf("%d %g %d\n", s.k, su.d, &ss == &gt); }
