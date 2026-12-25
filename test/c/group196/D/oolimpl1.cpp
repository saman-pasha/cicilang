struct A { int x; };
A::A() { }
struct B { int x; };
B::~B() { }
struct C { int x; };
C::C(const C &c) { }
struct D { int x; };
D &D::operator=(const D &c) { return *this; }
struct E { int x; };
E::E(E &&c) { }
struct F { F(int); };
F::F() { }
F::F(const F &) { }
struct G { G(const G &); };
G::G() { }
struct H { int a; };
H::H(int) { }
