// ... at file scope, in mem-initializers, default member initializers, a return, a new-expression and an assignment (1.6.196)
struct E { int x; }; struct P { int a; int : 8; int *b; const char *c; }; struct Q { int a; int : 0; int *b; int f() { return a; } }; struct R { int a; int : 8; int &b; int c; }; int k = 5, m = 6; char sb[2] = "s";
P gp = { 1, &k, sb }; Q gq = { 1, &m }; static R gr = { 1, k, 3 }; P ga[2] = { { 1, &k, "x" }, { 2, &m } };
struct M { P p; Q q; R r; M() : p{ 1, &k, sb }, q{ 2, &m }, r{ 1, k, 4 } {} }; struct N { P p = { 3, &m, "yz" }; int : 3; Q q{ 4, &k }; };
P rp() { return { 9, &m, "w" }; }
int main() { P *n = new P{ 1, &k, "q" }; auto l = P{ 2, &m, "r" }; static P sp = { 3, &m, "t" }; M x; N y; P as; as = { 4, &k, "u" };
  __builtin_printf("%d %d %d %d %d | %d %d %d | %d %d | %d %d %d %d %d\n", *gp.b, *gq.b, gr.b + gr.c, *ga[1].b, ga[0].c[0], *x.p.b, *x.q.b, x.r.c, y.p.c[1], *y.q.b, *n->b, *l.b, sp.c[0], as.c[0], *rp().b); delete n; }
