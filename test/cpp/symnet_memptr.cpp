// a pointer to a member of a class that the declarator names through a scope, and a prototype by one spelling of the class before a definition by another (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
namespace n1 { struct T { int v; }; namespace n2 { struct D { int w; T t; int get(int); }; }
  int g3(T (n2::D::*));
  int g4(int n2::D::*p, n2::D &d) { return d.*p; }
  int g5(int (n2::D::*f)(int), n2::D &d) { return (d.*f)(2); }
  int n2::D::get(int x) { return w + x; }
  int g3(T (n2::D::*p)) { n2::D d{1, {7}, }; return (d.*p).v; }
}
int main() { n1::n2::D d{3, {4}}; return n1::g3(&n1::n2::D::t) + n1::g4(&n1::n2::D::w, d) + n1::g5(&n1::n2::D::get, d); }
namespace m1 { struct D { int w; int get(int); }; int g8(int); int g9(D *, int D::*); int g10(int D::*); namespace n2 { struct E { int v; }; int h1(E &); } int g11(int n2::E::*); int g12(n2::E *); }
int m1::g8(int x) { return x; }
int m1::g9(m1::D *d, int m1::D::*p) { return d->*p; }
int m1::g10(int D::*p) { D d{4}; return d.*p; }
int m1::n2::h1(E &e) { return e.v; }
int m1::g11(int m1::n2::E::*p) { n2::E e{6}; return e.*p; }
int m1::g12(m1::n2::E *e) { return e->v; }
int main2() { m1::D d{3}; m1::n2::E e{5}; return m1::g8(1) + m1::g9(&d, &m1::D::w) + m1::g10(&m1::D::w) + m1::n2::h1(e) + m1::g11(&m1::n2::E::v) + m1::g12(&e); }
