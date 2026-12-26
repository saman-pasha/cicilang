struct P0 { int p; }; struct P1 : P0 { int q; }; struct P2 : P1 { int r; };
int f(const P0 &, const P0 &); int f(const P1 &, const P0 &); int f(const P0 *, const P0 *); int f(const P1 *, const P0 *);
void t(P0 p0, P2 p2) { f(p0, p0);
 f(p2, p2);
 f(&p0, &p2);
 f(&p2, &p2); }
