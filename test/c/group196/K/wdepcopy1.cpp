struct A { int x; A &operator=(const A &o) { x = o.x; return *this; } };
struct B { int x; B() {} B(const B &o) : x(o.x) {} };
struct D { int x; D() {} D &operator=(const D &) = default; };
struct E { int x; E() = default; E(const E &) = default; };
struct F { A a; };
template <class T> struct G { T t; G &operator=(const G &o) { t = o.t; return *this; } };
A f(A a) { A b = a; A c(a); (void)b; return c; }
void g(B &p, B &q) { p = q; p = q; }
void i(D &p, E &q, E &r) { D d = p; q = r; }
void j(F &p) { F q = p; }
void k(G<int> &p) { G<int> q = p; }
void unused(D &p);
struct H : A { }; void l(H &a) { H b = a; }
void byref(A &); void byval(E); void use(A &a, E &e) { byref(a); byval(e); }
