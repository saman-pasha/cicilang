struct Nc { Nc(); Nc(const Nc &) = delete; Nc &operator=(const Nc &) = delete; }; struct Mv { Mv(); Mv(Mv &&); Mv &operator=(Mv &&); };
struct A { Nc n; }; struct B : Nc { }; struct C { const int c = 1; int &r; C(int &x) : r(x) {} }; struct D { Mv m; }; struct E { A a; }; struct F { Nc ar[2]; }; struct G { G(); ~G() = delete; }; struct H { G g; H(); };
int main() {
  A a; A a2 = a;
  a2 = a;
  B b; B b2(b);
  b2 = b;
  int x; C c(x), c2 = c;
  c2 = c;
  D d; D d2 = d;
  d2 = d;
  E e; E e2 = e;
  e2 = e;
  F f; F f2(f);
  f2 = f;
  D d3 = static_cast<D &&>(d);
  Mv m; Mv m2 = m;
  m2 = m;
}
