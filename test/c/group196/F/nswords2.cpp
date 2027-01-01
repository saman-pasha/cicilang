namespace n {
struct A { int j; void m(); }; struct S; template <class T> struct V { T t; void m(int); }; template <class T> struct U; class P { int x; struct Q {}; protected: int y; public: P(int); };
struct B : P { }; struct C : virtual A { C(int); }; struct N1 { N1(int); }; struct N2 { N1 a; }; struct N3 : N1 { N3() {} }; struct T1 { N1 b; T1() {} };
struct Ab { virtual void v() = 0; }; union W { A a; int i; }; enum F { f1 };  struct Co { void c() const { j = 1; k(1); nope(); } int j; };
void h(const A &ca, S *s, V<A> v, P p, C c) {
  s->x;
  S s1;
  p.x = 1;
  p.y = 1;
  P::Q q;
  V<A>::zip z;
  v.m(ca);
  B bb;
  N2 n2;
  int i = v;
  V<A> *pv = &ca;
  auto x = V<A>(); int k = x;
  F f = 1;
  n::A na; int y = na;
}
A::A(int) {}
void A::zz() {}
void f2(A a, V<int> vi, int *ip) {
  sizeof(S);
  A *pa = vi;
  a ? 1 : 2;
  delete vi;
  (void) (a == vi);
}
}
struct Out { struct In { int q; }; In in; void m() { int i = in; In *p = 1; } void d(); }; void Out::d() { int i = in; }

