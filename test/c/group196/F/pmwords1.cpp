struct D { int v; const int c = 1; int g(int k) const { return v + k; } int h(int k) { return v; } }; struct E { int v; }; struct X : D {};
int main() { D d{3}; const D cd{4}; E e{5}; D *p = &d; const D *cp = &cd; int D::*q = &D::v; const int D::*cq = &D::c; int (D::*m)(int) = &D::h; int (D::*cm)(int) const = &D::g; X x;
  cd.*q = 1;
  d.*cq = 2;
  (cd.*m)(1);
  (cp->*m)(1);
  e.*q;
  p.*q;
  d->*q;
  *d.*q;
  d.*m(1);
  &cd->*q = 0;
  int *z = &(cp->*q);
  (d.*m)();
  (d.*cm)(1, 2);
  d.*5;
  p->*p;
  x.*q; -d.*q; !d.*q; ~p->*q;
  return 0; }
