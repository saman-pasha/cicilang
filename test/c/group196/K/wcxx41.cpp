struct P { int x; };
void h(P &p, P &q) { p = q; }
void i(int &p, int q) { p = q; }
void k(P p, P q) { p = q; }
void l(P *p, P q) { *p = q; }
void n(int p, P *q, P *r) { p = 1; q = r; }
void m() { P c, d{1}; c = d; P &e = c; e = d; int z; z = 1; }
