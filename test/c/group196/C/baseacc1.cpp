struct B { int b; }; struct P : private B { P(); }; struct R1 : B {}; struct R2 : B {}; struct RR : R1, R2 {};
B g11(P &p) { return p; }
void tk(B b); void g12(P &p, const P &q, RR &r) { tk(p); tk(q); B x = p; B y(q); B z{p}; tk(P()); tk(r); B w = r; x = p; }
B g13(RR &r) { return r; }
B g14() { return P(); }
struct Bc { int b; Bc(); Bc(const Bc &); }; struct Pc : private Bc { };
Bc h1(Pc &p) { return p; }
void tk(Bc b); void h2(Pc &p, const Pc &q) { tk(p); tk(q); Bc x = p; Bc y(q); Bc z{p}; tk(Pc()); x = p; }
