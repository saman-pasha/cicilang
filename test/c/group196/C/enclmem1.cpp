// 1.6.214: a data member of the class around a nested one in an unevaluated operand, beside the file's objects of the names ([expr.prim.id.general]/4)
extern "C" int printf(const char *, ...);
char k; char arr[7]; struct Pt { char x; }; Pt s; Pt *p;
namespace a { struct P { int k; double arr[3]; struct Pt { double x, y; } s; Pt *p; short b : 3;
  struct N { static_assert(sizeof(arr) / sizeof(arr[0]) == 3); static_assert(sizeof(s) == 16); static_assert(sizeof(s.x) == 8); static_assert(sizeof(p->y) == 8); static_assert(sizeof(*p) == 16); static_assert(sizeof(p) == 8); static_assert(sizeof(k + 1) == 4); static_assert(noexcept(k)); static_assert(sizeof(P::k) == 4);
    int f() { return sizeof(arr) + sizeof(s) + sizeof(s.x) + sizeof(p->y) + sizeof(*p) + sizeof(k + 1.0) + sizeof(arr[1]) + sizeof(&k) + sizeof(decltype(s)); } }; }; }
namespace b { struct B { long k; }; struct P { int k; struct N : B { int f() { return sizeof(k); } }; struct M { short k; int f() { return sizeof(k); } int g(char k) { return sizeof(k); } int h() { double k = 1; return sizeof(k); } }; struct O { int f() { struct L { int g() { return sizeof(k); } }; return L().g(); } }; }; }
namespace c { struct P { double k; int m() { struct L { char q[sizeof(k)]; int g() { return sizeof(k) + sizeof(q); } }; return L().g(); } struct N { template <class T> int t() { return sizeof(k) + sizeof(T); } int u() { auto l = [] { return (int)sizeof(k); }; return l(); } static int v() { return sizeof(k); } int h() { return [] { decltype(k) x = 1.5; return (int)(x * 2); }(); } }; }; }
namespace d { struct P { double k; struct N { decltype(k) d; decltype((k)) r; N(double &x) : d(1.5), r(x) {} }; struct M { auto z() -> decltype(k) { return 2.5; } decltype(k) w(decltype(k) a) { decltype(k) b = 0.5; return a / 2 + b; } }; struct Q { typedef decltype(k) T; T t; static decltype(k) s; }; }; }
decltype(d::P::Q::s) d::P::Q::s = 3.5;
template <class T> struct TP { T k; T arr[4]; struct N { char q[sizeof(k)]; enum { E = sizeof(arr) }; static const int c = sizeof(k); decltype(k) d; int f(int v = sizeof(arr)) { return sizeof(k) * 100 + v; } }; union U { char q[sizeof(k)]; }; };
template <class T> struct Z { static const int v = sizeof(T); }; struct ZQ { double k; struct N { int f() { return Z<decltype(k)>::v; } Z<decltype(k)> z; }; };
struct BB { double z; }; struct PP : BB { int k; struct N { struct O { static_assert(sizeof(z) + sizeof(k) == 12); int f() { return sizeof(z); } }; }; };
int main() {
  printf("%d\n", a::P::N().f()); printf("%d %d %d %d %d\n", b::P::N().f(), b::P::M().f(), b::P::M().g(1), b::P::M().h(), b::P::O().f());
  c::P x; c::P::N n; printf("%d %d %d %d %d\n", x.m(), n.t<char>(), n.u(), c::P::N::v(), n.h());
  double y = 3; d::P::N dn(y); dn.r = 4.5; d::P::Q dq; dq.t = 0.25; printf("%g %g %g %g %g %g\n", dn.d, y, d::P::M().z(), d::P::M().w(3), dq.t, d::P::Q::s);
  TP<double>::N tn; TP<short>::N tm; printf("%d %d %d %d %d %d %d\n", (int)sizeof(tn.q), (int)TP<double>::N::E, TP<short>::N::c, tn.f(), tm.f(), (int)sizeof(tn.d), (int)sizeof(TP<double>::U));
  ZQ::N zq; printf("%d %d %d\n", zq.f(), zq.z.v, PP::N::O().f()); return 0; }
