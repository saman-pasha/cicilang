// a constructor's reference member bound to a temporary ([class.base.init]/8; 1.6.214)
struct A { const int &r;
  A() : r(5) {} };
struct B { int k;
  const int &r; B(int x) : k(x),r(x + 1) {} };
struct C { int &&m; C() : m(3) {} };
struct D { const long &l; int q; D(int &i) : l(i), q(i) {} };
int f(); int &g(); struct E { int &a; const int &b; const unsigned &c; E(int &x, int (&z)[2], unsigned &u, bool t) : a(z[1]), b(t ? x : z[0]), c(u) {} };
struct F { const int &b; F() : b(f()) {} };
struct G { const int &b; G() : b(g()) {} };
struct H { int &&b; H(int &&x) : b(static_cast<int &&>(x)) {} };
struct I { int *const &p; I(int &x) : p(&x) {} };
struct J { const double &p; J(float &x) : p(x) {} };
template <class T> struct K { const T &p; K(const T &x) : p(x) {} }; K<int> kk(g());
struct M { const int &r; M(const M &) = default; M(int &x) : r(x) {} }; void q(M m) { M n(m); (void) n; }
struct N { const char *const &s; N() : s("abc") {} };
struct O { const int *const &r; O(int (&a)[3]) : r(a) {} };
struct Pc { const int &r; Pc(long x) : r((int) x) {} }; struct Ps { const int &r; Ps(int x) : r(static_cast<int>(x)) {} };
