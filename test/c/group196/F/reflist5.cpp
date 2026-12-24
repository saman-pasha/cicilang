extern "C" int printf(const char *, ...);
struct A { int a; int b = 4; int s() const { return a + b; } }; struct P { int a, b; }; struct T { int k; T(int x) : k(x + 1) {} ~T() { printf("~%d ", k); } }; struct N { T t; int z = 5; };
int x = 3; int f(const A &a) { return a.a * 10 + a.b; } int g(const P &p) { return p.a * 10 + p.b; } int h(const N &n) { return n.t.k * 10 + n.z; }
int main() { const A &l{x}; const A &l2{x, 7}; const P &p{x, 2}; const P &p1{x}; A &&rr{x}; const T &t{x}; const N &n{{x}}; const N &n2{x, 9}; const A &e{}; const A l3{x}; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", l.a, l.b, l2.b, p.b, p1.b, rr.b, t.k, n.t.k, n.z, n2.z, e.b, e.a, l3.b);
  printf("%d %d %d %d\n", f({x}), g({x}), h({x}), h({x, 1})); const A &d{.a = x}; const A &d2 = {x}; const A &d3 = A{x}; printf("%d %d %d\n", d.b, d2.b, d3.b); }
