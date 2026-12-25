template <class X> struct V { X x; V(int) : x(0) { int k = 2.5; } void m() { int j = 3.5; } };
template <class X, class Y> int f(X, Y) { int j = 3.5; return j; }
struct Q { };
void z(Q *q) {
  V<char *> v(1);
  v.m();
  V<const Q *> w(2);
  V<int (*)(char *, Q)> u(3);
  f(q, v);
  f<int *, const char *const *>(0, 0);
}
namespace n { template <class T> struct W { struct I { T t; int g() { return 4.5; } }; int operator<(int) { return 5.5; } operator int() { return 6.5; } template <class U> int k(U) { return 7.5; } ~W() { int i = 8.5; } }; }
int zz() { n::W<char *> w; n::W<const Q *>::I i; return i.g() + (w < 1) + w.k(1); }
