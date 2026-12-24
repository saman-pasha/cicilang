#include <cstdio>
struct B { int x; int y = 4; };
struct P { int a, b; };
B b1{1, 2}; P p1{1, 2}; const P p0{3, 4}; P &r = p1; P mk() { return {5, 6}; }
int main() { B e{b1}; P f{p1}; P g{p0}; P h{r}; P i{mk()}; B j = {b1}; P k = {p1}; P l{p1.a, p1.b}; auto m = P{p1}; P *n = new P{p1}; P a[2] = {{p1}, p0}; printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", e.y, f.b, g.b, h.b, i.b, j.y, k.b, l.b, m.b, n->b, a[0].b, a[1].b); delete n; static P s{p1}; printf("%d\n", s.b); }
