namespace n {
struct A { int j; }; struct B { int *z; B(int, int); }; struct D : A { int j; }; struct C { int z; };
A fa(); D fd(); enum E { q };
void h(A &a, A *pa, D &d, const A &ca, E e) {
  B &r1 = a;
  B &r2 = fa();
  B &r3 = *pa;
  B &r4 = 3;
  B &r5 = d;
  B &r6 = ca;
  B &r7 = e;
  B &r8 = "x";
  C &c1 = a;
  C &c2 = fa();
  C &c3 = d;
  C &c4 = 3;
  C &c5 = nullptr;
  D &d1 = a;
  D &d2 = fa();
  A &a1 = fd();
  A &a2 = ca;
  const B &k1 = a;
  const C &k2 = d;
  const D &k3 = a;
} }
