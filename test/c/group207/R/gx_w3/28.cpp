namespace n { struct A { int j; A(); }; struct D : A { int j; }; void k(D); void r(const D &);
void h(A &a) { k(a); r(a); const D &k3 = a; D k4 = a; D k5(a); } }
