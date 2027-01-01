namespace n { struct A { int j; }; struct D : A { int j; }; void k(D); void r(const D &);
void h(A &a) { k(a); r(a); } }
