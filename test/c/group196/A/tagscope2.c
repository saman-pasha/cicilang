/* a tag that a block mentions before it defines it, one that two functions define, and one that a parameter defines (C17 6.7.2.3) */
#include <stdio.h>
int f(void) { struct n *h = 0; struct n { struct n *nx; int v; } a = { 0, 3 }; h = &a; return h->v; }
int g(void) { struct n { char q; } z = { 1 }; return z.q + sizeof(struct n); }
struct s { int a; };
int o(void) { struct s x = { 1 }; struct s { char c; } y; y.c = 1; return sizeof x * 10 + sizeof(struct s) + y.c; }
int p(void) { struct s { long q[2]; } z; return sizeof z; }
int q(void) { struct t; struct t *p; struct t { int a; } x = { 7 }; p = &x; { struct t { char c[3]; } y; return p->a + sizeof y; } }
int r(void) { struct t { long q; } z; return sizeof z; }
#pragma clang diagnostic ignored "-Wvisibility"
int u(struct w { int a; } *p) { struct w c = *p; return c.a; }
struct w { long b[4]; };
int v(int k) { switch (k) { case 1: ; struct m { int a; } x; x.a = 1; k = x.a; default: ; struct m y; y.a = k; return y.a; } }
int main(void) { printf("%d %d %d %d %d %d %zu %d\n", f(), g(), o(), p(), q(), r(), sizeof(struct w), v(1)); return 0; }
