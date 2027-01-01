namespace n { struct B { int b; }; struct R1 : B {}; struct R2 : B {}; struct RR : R1, R2 {}; struct D3 : R1, B {}; struct Pr : private B {}; }
namespace m { struct D4 : n::R1, n::B {}; }
n::B *f(n::RR *p) { return p; }
int g(n::RR *p) { return p->b; }
n::B *h(n::Pr *p) { return p; }
struct O { struct In { int i; }; struct J1 : In {}; struct J2 : In {}; struct JJ : J1, J2 {}; }; O::In *k(O::JJ *p) { return p; }
