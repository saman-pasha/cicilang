struct P { struct In {}; typedef int Q9; }; struct Q {}; enum E1 { a1 }; enum E2 { a2 }; namespace n { struct P2 {}; struct R; } typedef P TP; using n::P2;
struct A { void f(P *); int g(P &) const; void h(P::In); Q k(); static P *s; void m(TP *); void o(n::P2 *); void u(const P &); void e(E1); template <class T> void t(P *, T); struct S2 {}; void w(S2 *); struct Q3; void x(Q3 *); void y(struct Q *); void z(P *&); };
void A::f(P *) {} int A::g(P &x) const { return 0; } void A::h(P::In) {} Q A::k() { return Q(); } P *A::s; void A::m(P *) {} void A::u(P const &) {} void A::e(E1) {} template <class T> void A::t(P *, T) {} void A::w(S2 *) {} struct A::Q3 {}; void A::x(Q3 *) {} void A::y(Q *) {} void A::z(P *&) {} void A::o(P2 *) {}
int main() {}
