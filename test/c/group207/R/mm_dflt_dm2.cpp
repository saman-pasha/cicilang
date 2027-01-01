extern "C" int printf(const char *, ...);
struct T { int v; T() : v(100) {} T(int x) : v(x) {} T(const T &o) : v(o.v) {} ~T() {} };
struct C0 { T m[2]; }; struct C1 { T a; C0 b = {{51}}; int s() const { return a.v * 1000 + b.m[0].v; } }; struct E0 { T m; int k; }; struct E1 { T a; E0 b = {51, 3}; int s() const { return a.v * 1000 + b.m.v + b.k; } }; struct F1 { T a; T b[2] = {51}; int s() const { return a.v * 1000 + b[0].v; } }; struct G1 { T a; C0 b = {51}; int s() const { return a.v * 1000 + b.m[0].v; } };
struct H1 { T a; C0 b = {{51}}; H1() {} int s() const { return a.v * 1000 + b.m[0].v; } }; struct I1 { C0 b = {{51}}; int s() const { return b.m[0].v; } }; struct J0 { int m[2]; }; struct J1 { T a; J0 b = {{51}}; int s() const { return a.v * 1000 + b.m[0]; } }; struct K0 { C0 c; }; struct K1 { K0 b = {{{51}}}; int s() const { return b.c.m[0].v; } };
#define X(C) { C x; C y{}; C z = C(); C *p = new C; C *q = new C[2]; C *r = new C(); C w[2]; printf(#C " %d %d %d %d %d %d %d\n", x.s(), y.s(), z.s(), p->s(), q[1].s(), r->s(), w[1].s()); delete p; delete[] q; delete r; }
int main() { X(C1) X(E1) X(F1) X(G1) X(H1) X(I1) X(J1) X(K1) return 0; }
