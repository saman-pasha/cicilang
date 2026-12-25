// a braced list assigned to a plain struct, a union and through a pointer, a reference and an element (1.6.196)
struct P { int a, b; }; union U { int i; double d; }; struct N { P p; int v[2]; const char *s; };
P g; P &r = g; P mk(int k) { P t; t = { k, k + 1 }; return t; }
struct C { P p; void set(int k) { p = { k, 4 }; } };
template <class T> T tm(int k) { T t; t = { k, 9 }; return t; }
int main() { P y; y = { 1, 2 }; P *q = &y; *q = { 3 }; r = { 5, 6 }; P a[2]; a[1] = { 7, 8 }; U u; u = { 9 }; N n; n = { { 1, 2 }, { 3, 4 }, "ab" }; n.p = { .a = 6, .b = 5 }; y = {}; C c; c.set(2); (y = { 4, 4 }).b = 7;
  __builtin_printf("%d %d %d %d %d %d %d %s %d %d %d %d %d\n", y.a, y.b, g.a, g.b, a[1].b, u.i, n.v[1], n.s, n.p.a, n.p.b, c.p.a, mk(3).b, tm<P>(2).b); return 0; }
