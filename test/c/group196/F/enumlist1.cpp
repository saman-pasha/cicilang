enum class C { x, y }; enum D { d0 }; enum E : unsigned char { e0 };
struct S { void m(C); static void s(C); S(C); S(); }; void v(C, int = 0); void o(C); void o(D); void r(const C &); void rr(C &&);
struct A { C c; int n; };
struct P { C c = {5}; C q{5}; D d{0}; E e = {1}; };
struct Q { C c; Q() : c({5}) {} Q(int) : c{5} {} };
C g1() { return {5}; }
D g2() { return {0}; }
E g3() { return {300}; }
C ga = {5};
E gb = {1};
C gc{5};
D gd{1};
C gf[2] = {{5}, C::x};
C gg[2] = {5, C::x};
void f() {
  S s; s.m({5});
  S::s({5});
  S s2({5});
  S s3{{5}};
  v({5});
  o({5});
  r({5}); rr({5});
  A a{{5}, 1};
  A a2 = {{5}, 1}; int n9({5});
  A a3{5, 1};
  C c1 = {C::x};
  C c3 = {5.0};
  C c4{5.0};
  E e1 = {e0}; E e2{e0}; E e3{255};
  D d1; d1 = {1};
  C c5; c5 = {5}; c5 = {5.5};
  static C c6 = {5};
  const C c7 = {5};
  int i = 0; C c8{i}; E e8{i}; long long ll = 1; C c9{ll};
  C c10 = C{5}; C c13{D::d0}; C c14({5});
}
