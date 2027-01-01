enum class E { a }; struct B { int b; }; struct D : B { int d; };
struct Plain { int v; Plain(int); }; struct DB { D *p; DB(D *); }; struct Cp { int &r; Cp(int &); };
struct H { Plain p; H(E e) : p(e) {} };
void f(E e, B b) {
  Plain p(e);
  DB y(&b);
  Cp c(5);
  Plain *q = new Plain(e); delete q;
  Plain t = Plain(e);
}
