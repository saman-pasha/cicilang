struct B { int b; }; struct P : private B { }; struct R1 : B {}; struct R2 : B {}; struct RR : R1, R2 {}; class K : public R1, public R2 {}; struct Q : P { };
const P *g1(const B *b) { return static_cast<const P *>(b); }
P &g2(B &b) { return static_cast<P &>(b); }
const P &g3(B &b) { return static_cast<const P &>(b); }
RR *g4(B *b) { return (RR *)b; }
RR &g5(B &b) { return static_cast<RR &>(b); }
K *g6(B *b) { return static_cast<K *>(b); }
Q *g7(B *b) { return static_cast<Q *>(b); }
P *g8(B *b) { return (P *)b; }
const RR *g9(const B *b) { return static_cast<const RR *>(b); }
P &&g10(B &&b) { return static_cast<P &&>(b); }
B g11(P &p) { return p; }
void tk(B b); void g12(P &p, const P &q, RR &r) { tk(p); tk(q); B x = p; B y(q); B z{p}; tk(r); B w = r; x = p; }
