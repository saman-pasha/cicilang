#include <cstdio>
namespace n1 {
struct A { int k; operator int() const { return k; } explicit operator double() const { return k + .5; } }; int go() { A a{4}; static double sd{a}; double d{a}; double e(a); return (int)((sd + d + e) * 2) - 27; }
}
namespace n2 {
struct A { int k; operator int() const { return k; } explicit operator double() const { return k + .5; } }; struct S { double d; S(A a) : d{a} {} }; int go() { A a{4}; S s(a); double *p = new double{a}; int r = (int)(s.d * 2 + *p * 2 + double{a} * 2) - 27; delete p; return r; }
}
namespace n3 {
struct A { operator int() { return 1; } operator long() const { return 2; } }; struct B { operator int() { return 0; } explicit operator bool() const { return true; } }; struct C { operator int *() { return nullptr; } explicit operator bool() const { return true; } }; struct D { operator int() const { return 0; } explicit operator bool() const { return true; } }; struct E { operator int() const { return 0; } operator bool() { return true; } };
int go() { A a; const A ca; B b; const B cb; C c; const C cc; D d; E e; const E ce; printf("%d %d %d %d %d %d %d\n", !b, !cb, !c, !cc, !d, !e, !ce); printf("%d %d %d %d\n", b && true, cb && true, c || false, cc || false); printf("%d %d %d\n", b ? 1 : 2, d ? 1 : 2, e ? 1 : 2); if (b) puts("b"); while (cb) { puts("cb"); break; } long l = a, m = ca; printf("%ld %ld %ld\n", l, m, a + 0L);  return 0; }
}
namespace n4 {
struct A { operator int() { return 1; } operator long() const { return 2; } }; struct G : A { operator char() const { return 'c'; } }; struct H { operator int() const { return 5; } }; struct I : H { operator long() { return 6; } }; struct P { operator const char *() const { return "k"; } operator char *() { static char b[] = "m"; return b; } }; void f(const char *s) { printf("%s ", s); } int g(long x) { return (int)x; }
int go() { G x; const G cx; I i; const I ci; P p; const P cp; int a = x; printf("%d %d %d\n", a, g(i), g(ci)); f(p); f(cp); puts(""); printf("%d %d %d\n", x + 0, i + 0, ci + 0); return 0; }
}
namespace n5 {
int f(const int (&x)[2]) { return 1; } int f(const int (&x)[3]) { return 2; } int f(const int (&x)[2][2]) { return 3; } int g(const double (&)[2]) { return 1; } int g(const int (&)[2]) { return 2; } int go() { return f({1, 2, 3}) * 100 + f({{1, 2}, {3, 4}}) * 10 + g({1, 2}) - 232; }
}
namespace n6 {
constexpr long g(long a, long b) { return a + b; } template <long N> struct R { static constexpr long num = N; }; template <class P> struct Q { long v; }; template <class P2, class Per> auto c3(Q<Per> q) -> Q<R<g(P2::num, Per::num)>> { return {q.v}; } template <class P2, class Per> Q<R<g(P2::num, Per::num)>> c4(Q<Per> q) { return {q.v}; } int go() { Q<R<2>> q{1}; return (int)(c3<R<3>>(q).v + c4<R<3>>(q).v) - 2; }
}
namespace n7 {
template <class T> constexpr long g(T a, T b) { return a + b; } template <long N> struct R { static constexpr long num = N; }; template <class P> struct Q { long v; template <class P2> auto conv() const -> Q<R<g(P2::num, P::num)>> { return {v}; } }; int go() { Q<R<2>> q{1}; return (int)q.conv<R<3>>().v - 1; }
}
namespace n8 {
constexpr long g(long a) { return a; } template <long N> struct R { static constexpr long num = N; }; template <class P> R<g(P::num)> f() { return {}; } template <class P> R<(P::num)> h() { return {}; } template <class P> R<sizeof(P::num)> k() { return {}; } int go() { return (int)decltype(f<R<4>>())::num - 4; }
}
namespace n9 {
template <class T> struct V { typedef T type; }; template <class T> struct W { V<T> f(T::x a); V<V<T>> g(T::x a) const; void h(V<T> b, T::x a); };
int go() {  return 0; }
}
namespace n10 {
struct Pt { struct { int x, y; }; const char *name; }; int use(Pt p) { return p.x + p.y + p.name[0]; } int go() { return use({{2, 3}, "u"}) - 5 - 'u'; }
}
namespace n11 {
struct Pt { struct { int x, y; }; const char *name; }; int use(Pt p) { return p.x + p.y; } int go() { return use({2, 3, "u"}) + use({1}) + use({{1}}) - 7; }
}
namespace n12 {
struct U { union { int i; float f; }; int k; }; int use(U p) { return p.i + p.k; } int use(const char *) { return 0; } int go() { return use({{2}, 3}) + use({1, 2}) - 8; }
}
namespace n13 {
struct Pt { struct { int x, y; }; const char *name; }; Pt mk(int a) { return {{a, 2}, "m"}; } int go() { return mk(3).y - 2; }
}
namespace n14 {
struct Pt { struct { int x, y; }; const char *name; }; int use(Pt p) { return p.x + p.y; } int go() { return use(Pt{{2, 4}, "v"}) - 6; }
}
namespace n15 {
struct Pt { struct { int x, y; }; const char *name; }; int go() { Pt *n = new Pt{{6, 7}, "n"}; int r = n->x; delete n; Pt a[] = {{{1, 2}, "a"}, {{5}, "b"}}; return r + a[0].y + a[1].y - 8; }
}
namespace n16 {
struct Pt { struct { int x, y; }; const char *name; }; int go() { Pt p; p = {{1, 2}, "k"}; p = Pt{{3}, "l"}; struct Z { Pt q; int z; } z{{{1, 2}, "h"}, 4}; return p.x + z.q.y + z.z - 9; }
}
namespace n17 {
union E { struct { int x, y; }; long l; constexpr E(int a) : x(a), y(a + 1) {} constexpr int s() const { return x + y; } }; constexpr E ce(4); static_assert(ce.s() == 9 && ce.y == 5); int go() {  return 0; }
}
namespace n18 {
union B { struct { int x, y; }; long l; constexpr int sx() const { return x; } }; constexpr B cb{{3, 4}}; static_assert(cb.sx() == 3 && cb.y == 4); int go() {  return 0; }
}
namespace n19 {
struct P { signed char a; int b, c; }; struct Q { signed char a; Q() = default; virtual void f() {} }; struct R : P { int d; };
int f(P p) { return p.a; } P mk() { return P(301, 2); } struct H { P p; H() : p(302, 2.5) {} };
int go() {
  P r = P(301, 2);
  P *h = new P(302, 2.5);
  auto q = P(303, 1.5);
  f(P(304, 1));
  const P &cr = P(305);
  P t(306, 1);
  static P u(307, 1);
  R w(P(1, 2), 2.5);
  R x = R(P(308, 2), 2.5);
  delete h;
 return 0; }
}
int main() {
  printf("1: "); printf("= %d\n", n1::go());
  printf("2: "); printf("= %d\n", n2::go());
  printf("3: "); printf("= %d\n", n3::go());
  printf("4: "); printf("= %d\n", n4::go());
  printf("5: "); printf("= %d\n", n5::go());
  printf("6: "); printf("= %d\n", n6::go());
  printf("7: "); printf("= %d\n", n7::go());
  printf("8: "); printf("= %d\n", n8::go());
  printf("9: "); printf("= %d\n", n9::go());
  printf("10: "); printf("= %d\n", n10::go());
  printf("11: "); printf("= %d\n", n11::go());
  printf("12: "); printf("= %d\n", n12::go());
  printf("13: "); printf("= %d\n", n13::go());
  printf("14: "); printf("= %d\n", n14::go());
  printf("15: "); printf("= %d\n", n15::go());
  printf("16: "); printf("= %d\n", n16::go());
  printf("17: "); printf("= %d\n", n17::go());
  printf("18: "); printf("= %d\n", n18::go());
  printf("19: "); printf("= %d\n", n19::go());
  return 0;
}
