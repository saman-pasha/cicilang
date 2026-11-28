// What the rules of a value of no conversion, of a record's cast and of a scalar for a class keep (1.6.59)
#include <cstdio>
struct S { int a; };
struct L { long n; operator long() const { return n * 2; } };
struct P { int *p; operator int *() const { return p; } };
struct K { int v; K(int x) : v(x) {} };
struct J { int v; J(S s) : v(s.a) {} J(int a, int b = 10) : v(a + b) {} };
struct R { int v; R(const S &s) : v(s.a * 3) {} };
struct T2 { int v; T2(S s) : v(s.a) {} template <class X> T2(X x) : v((int) x + 50) {} };
struct P2 { int x; P2(int a, int b) : x(a + b) {} };
union U { int i; float f; };
static int h(S s) { return s.a; }
static int hr(const S &s) { return s.a + 1; }
static int k(K x) { return x.v; }
static int q(S s) { return s.a + 100; }
static int q(long n) { return (int) n + 1; }
static long back(L l) { return l; }
static int *backp(P p) { return p; }
struct M { int m(const S &s) { return s.a; } int m(double d) { return (int) d * 2; } int v(S s) { return s.a + 7; } };
int main() {
  int g = 41;
  L l{5};
  long a = l;
  long b;
  b = l;
  long c = (long) l;
  long d = static_cast<long>(l);
  P p{&g};
  int *ip = p;
  int *jp = (int *) p;
  std::printf("%ld %ld %ld %ld %ld %d %d\n", a, b, c, d, back(l), *ip + *jp, *backp(p));
  K x = 4;
  K y(5);
  x = 6;
  std::printf("%d %d %d\n", x.v, y.v, k(7));
  std::printf("%d %d %d\n", h({3}), h(S{4}), hr({5}));
  M o;
  std::printf("%d %d %d %d %d\n", q(3), q(S{4}), o.m(5), o.m(S{6}), o.v({8}));
  J j1(3);
  J j2(S{4});
  R r1(S{5});
  J j3 = J(6, 1);
  J j4 = J(S{9});
  J *jp2 = new J(2);
  T2 t2(3);
  T2 t3(S{8});
  std::printf("%d %d %d %d %d %d %d %d\n", j1.v, j2.v, r1.v, j3.v, j4.v, jp2->v, t2.v, t3.v);
  delete jp2;
  U u{7};
  S s{11};
  S t = s;
  t = S{12};
  (void) s;
  const S &cs = static_cast<const S &>(s);
  std::printf("%d %d %d %d\n", u.i, t.a, cs.a, reinterpret_cast<S &>(t).a);
  const S &cr = (const S &) t;
  S &&rr = static_cast<S &&>(t);
  const S &kr = const_cast<const S &>(t);
  P2 pa(1, 2);
  P2 pb(pa);
  P2 pc = pb;
  std::printf("%d %d %d %d %d\n", cr.a, rr.a, kr.a, ((S &) t).a, pc.x);
  return 0;
}
