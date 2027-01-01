// What the rules of a value-initialization and of a default constructor keep (1.6.62): braces of an aggregate,
// value-initialized zeroes, unions with a default member initializer or their own members, a virtual base built
// by the complete object's initializer, an inherited constructor, a default argument that is an aggregate's braces
#include <cstdio>
#include <vector>
#include <string>
struct X { X() = delete; int a; };                 // C++17's aggregate: its braces initialize it member by member
struct P { const int c; int d; };                  // a const member: its braces give it a value
struct Q { int &r; };
struct Z { int a; Q q; };
struct D { int a = 7; int b; };
struct M { M() : v(5) {} int v; };
union U1 { M m; int i = 3; };                      // a default member initializer: the union is default-constructible
union U2 { int i; float f; };
union U3 { M m; int i; U3() : i(9) {} ~U3() {} };  // its own constructor and destructor
struct H { union { int i = 4; M m; }; };           // an anonymous union with a default member initializer
struct A { A(int x) : x(x) {} int x; };
struct B : virtual A { B() : A(1) {} };
struct C : B { C() : A(2) {} };                    // the complete object builds its virtual base
struct E { E(int = 6) {} };
struct F : E { using E::E; };
struct G { G() {} int g = 8; };
typedef int A3[3];
union U4 { M m; int i; U4() : i(12) {} int get() const { return i; } };   // a union class with its own constructor
struct N1 { ~N1() {} int v; };
struct H2 { union { N1 n; int i; }; H2() : i(13) {} ~H2() {} };          // its own destructor over a variant member's
struct R1 { int &r; int s; };
struct R2 { int &r; R1 inner; };
union U5 { const int a; int b; };                                         // one variant member not const
struct Y1 { int &r; Y1(int &k) : r(k) {} };
Y1 make1(int &k) { return {k}; }
int gk = 14;
struct RD { int &r = gk; int x; };                                        // a reference member's default member initializer
struct A2 { A2(int x) : x(x) {} int x; };
struct B2 : virtual A2 { virtual int f() = 0; int b = 18; };              // abstract: its virtual base is the complete object's
struct C2 : B2 { C2() : A2(15) {} int f() { return x; } };
struct D3 { int d = 1; };
struct B3 : D3, virtual A2 { virtual int g() = 0; };                      // ... a held one, after a base of storage
struct C3 : B3 { C3() : A2(16) {} int g() { return x + d; } };
template <class T> T made() { return T(); }
int sum3(const int *p) { return p[0] + p[1] + p[2]; }
template <class T> T braced() { return T{}; }
int byagg(X x = X{}) { return x.a; }
int main() {
  X x = X{};
  X *px = new X{};
  P p = P{};
  P *pp = new P{};
  int k = 11;
  Q q{k};
  Z z{1, {k}};
  Z *pz = new Z{2, {k}};
  D d{};
  D dd = D();
  U1 u1;
  U2 u2{};
  U2 u2b = U2();
  U3 u3;
  H h;
  C c;
  F f;
  G g = G();
  std::vector<int> *pv = new std::vector<int>{4, 5, 6};
  std::string s = std::string{};
  U4 u4;
  H2 h2;
  R1 r1{k};
  R2 r2{k, {k, 4}};
  R1 ra[2] = {{k}, {k, 5}};
  U5 u5{};
  Y1 y1 = make1(k);
  RD rd{};
  C2 c2;
  C3 c3;
  int hidden = 0;
  { auto P = [] { return 19; }; hidden = P(); }                           // a local that hides the type's name: its call
  std::printf("%d %d %d %d %d\n", x.a, px->a, p.c, p.d, pp->c + pp->d);
  std::printf("%d %d %d %d\n", q.r, z.q.r + z.a, pz->a, d.a * 10 + d.b);
  std::printf("%d %d %d %d %d\n", dd.a, u1.i, u2.i, u2b.i, u3.i);
  std::printf("%d %d %d %d\n", h.i, c.x, g.g, sum3(A3{}));
  std::printf("%d %d %d %zu %d\n", made<int>(), braced<int>(), made<D>().a, pv->size(), (int)s.size());
  std::printf("%d %d %d\n", braced<X>().a, made<M>().v, byagg());
  std::printf("%d %d %d %d %d %d %d %d\n", u4.get(), h2.i, r1.r + r1.s, r2.inner.s, ra[1].s + ra[0].s, u5.b, y1.r, braced<P>().d);
  std::printf("%d %d %d %d %d\n", rd.r + rd.x, c2.f(), c3.g(), c2.b, hidden);
  delete px; delete pp; delete pz; delete pv;
  return 0;
}
