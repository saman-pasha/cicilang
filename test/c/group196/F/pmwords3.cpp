struct D { int v; int h(int k) { return v; } }; struct S { int (D::*m)(int); int D::*q; }; int (D::*gm)(int) = &D::h;
int main() { D d{3}; int (D::*m)(int) = &D::h; int D::*q = &D::v; S s{m, q};
  m(1);
  q(2);
  gm(3);
  s.m(4);
  d.*m(1);
  (*m)(5);
  int k = (d.*s.m)(1) + d.*s.q;
  return k; }
template <class T> int t(T x, int (D::*m)(int)) { return m(1); }
