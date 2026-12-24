struct B { int b; B(); B(const B &); };
struct P : private B { P(); };
class C : B { };
struct M : P { };
struct E : protected B { };
template <class T> struct Tm : private T { };
void take(const B *b); void taker(const B &b); void takev(B b); void taker2(B &&b); void takep(B *const *);
const B *f1(P *p) { const B *x = p; const B *y = static_cast<const B *>(p); const P *cp = p; const B *z = cp; return p; }
const B &f2(P &p) { const P &q = p; const B &r = q; B &&s = static_cast<P &&>(p); return p; }
B f3(P &p) { return p; }
B f4() { return P(); }
void f5(P &p, M &m, E &e) { taker2(P()); takev(m); B x = p; B y(p); B z{p}; new B(p); taker(p); taker(m); }
void f6(Tm<B> *t) { B *x = t; }
struct Z { B *q; Z(P *p) : q(p) {} B *g(P *p) { q = p; return p; } };
struct Ag { B *q; B &r; }; void f7(P *p, C *c) { Ag a = { p, *p }; B *arr[2] = { p, c }; }
struct F : E { void k(E *e, F *f) { B *x = f; B *y = e; B *z = this; } };
auto l = [](P *p) { B *x = p; return x; };
