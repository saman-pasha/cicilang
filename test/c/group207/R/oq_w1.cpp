struct A { bool operator==(const A &) { return true; } }; struct B { bool operator==(B) { return true; } }; struct C { int v; };
bool operator==(C &a, const C &b) { return true; }
struct D { bool operator==(const D &); bool operator!=(const D &); }; template <class T> struct E { bool operator==(const E &) { return true; } };
struct F { virtual bool operator==(const F &) { return true; } }; struct G : F { bool operator==(const F &) override { return true; } };
struct P { int v; }; bool operator==(const P &, P &) { return true; }
bool operator==(P &, const P &) { return true; }
struct R { bool operator==(R &) const { return true; } };
bool operator==(R &, const R &) { return false; }
struct X { int v; bool operator==(const X &) const; operator int() const; }; bool operator==(int, const X &);
struct Q { int v = 0; }; struct Z { template <class T> Q operator==(const T &) { return {}; } template <class T> Q operator!=(T &&) { return {}; } };
struct Al { int v; operator int() const { return v; } }; struct Bl { int v; bool operator==(int) const { return true; } }; struct Cl { int v; bool operator<(const Cl &) const { return true; } }; struct Dl { int v; }; bool operator==(Dl, Dl) { return true; }
int main() {
  A a, a2; B b, b2; C c, c2; D d, d2; E<int> e, e2; const A ca; G g, g2; P p, p2; R r, r2; const R cr; X x; Z z; const Q cq;
  (void)(a == a2);
  (void)(a != a2);
  (void)(b == b2);
  (void)(c == c2);
  (void)(c != c2);
  (void)(d == d2);
  (void)(d != d2);
  (void)(e == e2);
  (void)(a == ca);
  (void)(ca == ca);
  (void)(g == g2);
  (void)(p == p2);
  (void)(r == r2);
  (void)(cr == r);
  (void)(r == cr);
  (void)(x == x);
  (void)(1 == x);
  (void)(x == 1);
  (void)(z != cq);
  Al al; Bl bl; Cl cl, cl2; Dl dl;
  (void)(al == bl);
  (void)(bl == al);
  (void)(cl > cl2);
  (void)(cl <= cl2);
  (void)(dl != dl);
  (void)(dl == 1);
  (void)(1 == dl);
  (void)(bl < 1);
  (void)(nullptr == dl);
  return 0;
}
