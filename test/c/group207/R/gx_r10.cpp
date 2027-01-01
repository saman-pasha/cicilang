#include <cstdio>
namespace n1 {
namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } int go() { int k = 3; int (*a)(int) = n::k; return a(k) - 4; }
}
namespace n2 {
namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } int go() { int k = 3; int (*a)(int) = &n::k; return a(k) - 4; }
}
namespace n3 {
namespace n { int j(int x) { return x + 1; } } int go() { int j = 3; int (*a)(int) = n::j; return a(j) - 4; }
}
namespace n4 {
namespace n { int j(int x) { return x + 1; } } int go() { int j = 3; int (*a)(int) = &n::j; return a(j) - 4; }
}
namespace n5 {
namespace n { template <class T> int t(T x) { return x + 1; } } int go() { int t = 3; int (*a)(int) = n::t; return a(t) - 4; }
}
namespace n6 {
namespace n { template <class T> int t(T x) { return x + 1; } } int go() { int t = 3; int (*a)(int) = &n::t; return a(t) - 4; }
}
namespace n7 {
namespace n { template <class T> int t(T x) { return x + 1; } } int go() { int t = 3; int (*a)(int) = &n::t<int>; return a(t) - 4; }
}
namespace n8 {
namespace n { int j(int x) { return x + 1; } } int ap(int (*f)(int)) { return f(0); } int go() { int j = 3; return ap(n::j) + ap(&n::j) - 2; }
}
namespace n9 {
namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } int ap(int (*f)(int)) { return f(0); } int go() { int k = 3; return ap(n::k) + ap(&n::k) - 2; }
}
namespace n10 {
namespace n { template <class T> int t(T x) { return x + 1; } } int ap(int (*f)(int)) { return f(0); } int go() { int t = 3; return ap(n::t) + ap(&n::t) - 2; }
}
namespace n11 {
namespace n { int j(int x) { return x + 1; } } struct M { int j; int f() { int (*a)(int) = n::j; return a(1); } int g() { int (*a)(int) = &n::j; return a(1); } int (*h)(int) = n::j; int (*i)(int) = &n::j; }; int go() { M m{5}; return m.f() + m.g() + m.h(1) + m.i(1) - 8; }
}
namespace n12 {
namespace n { int k(int x) { return x + 1; } int k(long x) { return x + 2; } } struct M { int k; int f() { int (*a)(int) = n::k; return a(1); } int g() { int (*a)(int) = &n::k; return a(1); } int (*h)(int) = n::k; int (*i)(int) = &n::k; }; int go() { M m{5}; return m.f() + m.g() + m.h(1) + m.i(1) - 8; }
}
namespace n13 {
namespace n { template <class T> int t(T x) { return x + 1; } } struct M { int t; int f() { int (*a)(int) = n::t; return a(1); } int g() { int (*a)(int) = &n::t; return a(1); } int (*h)(int) = n::t; int (*i)(int) = &n::t; }; int go() { M m{5}; return m.f() + m.g() + m.h(1) + m.i(1) - 8; }
}
namespace n14 {
struct E { }; struct D : E { int x; }; D d{{}, 1}; int go() { return d.x - 1; }
}
namespace n15 {
struct E { }; struct F { }; struct D : E, F { int x; }; D d{{}, {}, 1}; D e{E{}, F{}, 2}; D f{{}, F(), 3}; int go() { return d.x + e.x + f.x - 6; }
}
namespace n16 {
struct E { }; struct A { int a; }; struct D : A, E { int x; }; D d{{4}, {}, 1}; D e{4, {}, 1}; D g{A{1}, E{}, 2}; int go() { return d.x + d.a + e.a + e.x + g.a + g.x - 13; }
}
namespace n17 {
struct E { }; struct A { int a; }; struct D : E, A { int x; }; D d{{}, {4}, 1}; D e{{}, 4, 1}; D f{E(), 4, 1}; E s; D g{s, 4, 1}; int go() { return d.x + d.a + e.a + e.x + f.a + f.x + g.a + g.x - 20; }
}
namespace n18 {
struct E { }; struct D : E { int x; }; struct G : D { int y; }; G g{{{}, 1}, 2}; G h{D{{}, 3}, 4}; int go() { D d = D{{}, 3}; return g.x + g.y + h.x + h.y + d.x - 13; }
}
namespace n19 {
struct E { }; struct M { E e; int x; }; M m{{}, 1}; M n{E(), 2}; E s; M o{s, 3}; int go() { return m.x + n.x + o.x - 6; }
}
namespace n20 {
struct E { }; template <class T> struct W : E { T v; }; W<int> w{{}, 3}; template <class B> struct Z : B { int k; }; Z<E> z{{}, 4}; Z<E> y{E{}, 5}; int go() { return w.v + z.k + y.k - 12; }
}
namespace n21 {
struct S { }; int f2() { int operator+(S, int); S s; return s + 1; } int operator+(S, int) { return 0; } int go() { return f2(); }
}
namespace n22 {
template <class T> struct B { static T *const fixed; static const B *q; static T (*f)(int); static B &r; static T a[3]; };
template <class T> T *const B<T>::fixed = 0;
template <class T> const B<T> *B<T>::q = 0;
template <class T> T (*B<T>::f)(int) = 0;
template <class T> T B<T>::a[3] = {};
template <class T> T *volatile const &g(T *const &x) { return x; }
int go() {  return 0; }
}
namespace n23 {
template <class T> struct B { typedef T V; static V *const fixed; static V const q; V *const g(); };
template <class T> typename B<T>::V *const B<T>::fixed = 0;
template <class T> typename B<T>::V const B<T>::q = 0;
template <class T> typename B<T>::V *const B<T>::g() { return 0; }
template <class T> const B<T>::V h(T) { return 0; }
int go() {  return 0; }
}
namespace n24 {
template <class... Ts> int v(Ts &...xs) { return sizeof...(xs); }
int go() { int i = 4; const int c = 5; double d = 1; printf("%d %d %d\n", v(i, c, d), v(), v(c, c)); return 0; }
}
namespace n25 {
template <class T> struct is_c { static const int value = 0; }; template <class T> struct is_c<const T> { static const int value = 1; };
template <class... Ts> int v(Ts &...xs) { return (0 + ... + is_c<Ts>::value); }
template <class T, class... Ts> int w(T &x, Ts &...xs) { return is_c<T>::value * 10 + v(xs...); }
int go() { int i = 4; const int c = 5; const double d = 1; printf("%d %d %d %d\n", v(i, c, d), v(), v(c, c), w(c, i, d)); return 0; }
}
namespace n26 {
template <class T> struct k { static const int value = 0; }; template <class T> struct k<const T> { static const int value = 1; }; template <class T> struct k<volatile T> { static const int value = 2; }; template <class T> struct k<const volatile T> { static const int value = 3; };
template <class T> int f(T &) { return k<T>::value; }
template <class... Ts> int v(Ts &...xs) { int r = 0; ((r = r * 10 + k<Ts>::value), ...); return r; }
template <class... Ts> int cv(const Ts &...xs) { int r = 0; ((r = r * 10 + k<Ts>::value), ...); return r; }
template <class... Ts> int vv(volatile Ts &...xs) { int r = 0; ((r = r * 10 + k<Ts>::value), ...); return r; }
template <class T> int cf(const T &) { return k<T>::value; }
template <class T> int vf(volatile T &) { return k<T>::value; }
struct S { int a; };
int go() { int i = 0; const int c = 1; volatile int o = 2; const volatile int cvi = 3; S s{1}; const S cs{2}; volatile S vs{3}; int a[2] = {}; const int ca[2] = {}; int *p = 0; int *const cp = 0; const int *pc = 0;
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", f(i), f(c), f(o), f(cvi), f(s), f(cs), f(vs), f(a), f(ca), f(p), f(cp), f(pc));
  printf("%d %d %d\n", v(i, c, o, cvi, s, cs, vs), v(a, ca, p, cp, pc), v(c, c, i));
  printf("%d %d %d\n", cv(i, c, o, cvi, s, cs, vs), cv(a, ca, p, cp, pc), cv(c, c, i));
  printf("%d %d\n", vv(i, c, o, cvi), vv(p, cp, pc));
  printf("%d %d %d %d %d %d %d %d\n", cf(i), cf(c), cf(o), cf(cvi), vf(i), vf(c), vf(o), vf(cvi)); return 0; }
}
namespace n27 {
typedef unsigned long mysz; typedef int I; static int h(I a, mysz b = 2); static int h(int a, unsigned long b) { return a * 10 + (int)b; } int h(const char *s) { return 7; }
int go() { return h(1); }
}
namespace n28 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); }
constexpr Q k = (f(1), f(2)); int go() { return k.v - 2; }
}
namespace n29 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); }
constexpr Q l = ((void)0, Q(3)).neg(); int go() { return l.v + 3; }
}
namespace n30 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } }; constexpr Q f(long v) { return Q(v); }
int go() { Q l = ((void)0, Q(3)).neg(); Q m = ((void)0, Q(4)); Q n((f(1), Q(5))); return l.v + 3 + m.v - 4 + n.v - 5; }
}
namespace n31 {
struct Q { long v; Q(long a) : v(a) {} Q neg() const { return Q(-v); } ~Q() {} }; Q f(long v) { return Q(v); } Q l = ((void)0, Q(3)).neg(); Q m = ((void)0, Q(4)); Q n((f(1), Q(5))); Q o = (f(1), f(2));
int go() { return l.v + 3 + m.v - 4 + n.v - 5 + o.v - 2; }
}
namespace n32 {
struct Q { long v; constexpr explicit Q(long a) : v(a) {} constexpr Q neg() const { return Q(-v); } }; int g() { return 1; }
Q l = (g(), Q(3)).neg(); Q m = (g(), Q(4)); int go() { return l.v + 3 + m.v - 4; }
}
namespace n33 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; }
Q l = (g(), Q(3)).neg(); int go() { return l.v + 3; }
}
namespace n34 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; }
Q m = (g(), Q(4)); int go() { return m.v - 4; }
}
namespace n35 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; }
long m = (g(), Q(4)).v; int go() { return m - 4; }
}
namespace n36 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; } int h(const Q &q) { return q.v; }
int m = h((g(), Q(4))); int go() { return m - 4; }
}
namespace n37 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; } Q f(int k) { return Q(k); }
Q m = (g(), f(4)).neg(); int go() { return m.v + 4; }
}
namespace n38 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; } struct R { Q q; R() : q((g(), Q(4)).neg()) {} Q r = (g(), Q(5)).neg(); static Q s; }; Q R::s = (g(), Q(6)).neg();
int go() { R r; return r.q.v + 4 + r.r.v + 5 + R::s.v + 6; }
}
namespace n39 {
struct Q { long v; explicit Q(long a) : v(a) {} Q neg() const { return Q(-v); } }; int g() { return 1; } 
int go() { static Q s = (g(), Q(6)).neg(); long k = (g(), Q(7)).neg().v; const Q &r = (g(), Q(8)); return s.v + 6 + k + 7 + r.v - 8; }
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
  printf("20: "); printf("= %d\n", n20::go());
  printf("21: "); printf("= %d\n", n21::go());
  printf("22: "); printf("= %d\n", n22::go());
  printf("23: "); printf("= %d\n", n23::go());
  printf("24: "); printf("= %d\n", n24::go());
  printf("25: "); printf("= %d\n", n25::go());
  printf("26: "); printf("= %d\n", n26::go());
  printf("27: "); printf("= %d\n", n27::go());
  printf("28: "); printf("= %d\n", n28::go());
  printf("29: "); printf("= %d\n", n29::go());
  printf("30: "); printf("= %d\n", n30::go());
  printf("31: "); printf("= %d\n", n31::go());
  printf("32: "); printf("= %d\n", n32::go());
  printf("33: "); printf("= %d\n", n33::go());
  printf("34: "); printf("= %d\n", n34::go());
  printf("35: "); printf("= %d\n", n35::go());
  printf("36: "); printf("= %d\n", n36::go());
  printf("37: "); printf("= %d\n", n37::go());
  printf("38: "); printf("= %d\n", n38::go());
  printf("39: "); printf("= %d\n", n39::go());
  return 0;
}
