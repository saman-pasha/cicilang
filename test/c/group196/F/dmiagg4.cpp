extern "C" int printf(const char *, ...);
struct A { int a = 1; int b = a + 1; };
struct U { A q[3]; int m[4]; A w; };
struct X { U u; int z; };
int f(U u) { return u.q[2].b + u.w.b; } int g(const X &x) { return x.u.q[1].b * 10 + x.u.w.b + x.z; }
U mk() { return {{{4}}}; } U mk2() { return U{{{4}}, {}, {6}}; }
int main() { printf("%d %d %d %d\n", f(U{{{5}}}), f({{{5}}}), f(U{}), g(X{{}, 3})); X *p = new X{{{{3}}}, 4}; printf("%d %d %d\n", p->u.q[0].b, p->u.q[1].b, p->u.w.a); delete p; printf("%d %d %d\n", mk().q[1].b, mk2().q[2].a, mk2().w.b); auto u = U{}; X x = X{U{{{8}}}, 9}; printf("%d %d %d\n", u.w.b, x.u.q[0].b, x.u.w.b); }
