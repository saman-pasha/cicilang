struct A { A(); A(int); int x; }; struct E {}; struct D { int q = 1; }; struct F { F() = default; int x; }; struct G { G(int); }; enum En { X1 }; class H { public: H(int = 0); };
struct A gg(); A hh(); int ii();
int g2(int m) {
  A a();
  int i();
  A b(int());
  E e();
  D d();
  F f();
  G g();
  H h();
  void v();
  int *p();
  A *q();
  En en();
  bool bo();
  char ch();
  int &r();
  extern int ex();
  int two(), three();
  int z, y();
  int w(int);
  int w2(void);
  A c(A());
  A c2(A(), int());
  double dd(A (x));
  A c3(int(m));
  auto l = [] { A la(); return 0; };
  static int si;
  const A ca();
  A noex() noexcept;

  return 0; }
struct M { void f() { A a(); } A b(); };
template <class T> void t() { A b(); }
int main() { t<A>(); }
