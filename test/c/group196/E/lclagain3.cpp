extern "C" int printf(const char *, ...);
struct B { static int f() { return 2; } int v = 7; }; struct T { int k = 100; };
template <class X> struct W { X x; static int sz() { return sizeof(X); } };
namespace n { struct T { int nk = 200; }; int g() { T a; struct T { int l = 300; }; T b; { T c; struct T { int m = 400; } d; T e; printf("%d %d %d %d %d ", a.nk, b.l, c.l, d.m, e.m); } T z; return z.l; } }
int main() {
  struct point { int x; int get() const { return x; } static int s() { return 5; } struct In { int q = 8; }; }; point point = { 3 }; struct point p2 = { 4 }; const auto &r = point; point.x++;
  printf("%d %d %d %d %d %zu\n", point.x, p2.x, r.get(), point::s(), point::In().q, sizeof(struct point));
  struct P { int x; }; auto l = [](P P) { return P.x + 1; }; auto l2 = [&] { P q = P{ 9 }; int P = 3; return P + q.x; }; printf("%d %d\n", l(P{ 6 }), l2());
  { P a = { 1 }; int P = 2; { struct P b = { 5 }; printf("%d %d %d\n", a.x, P, b.x); } } W<P> w = { { 77 } }; printf("%d %d\n", w.x.x, W<P>::sz()); for (int P = 0; P < 2; P++) printf("%d ", P); P last = P{ 12 }; printf("%d\n", last.x);
  struct T { int a = 1; static int f() { return 1; } }; { T t0; using T = B; T t; printf("%d %d %d\n", T::f(), t.v, t0.a); } { typedef T T2; T2 u; enum T { A = 6 }; T e = A; printf("%d %d\n", u.a, (int) e); } { enum class T { Z = 9 }; printf("%d\n", (int) T::Z); }
  struct D : T { int d = 2; }; { T *T = nullptr; printf("%d\n", T == nullptr); } D d; T t = d; printf("%d %d %d\n", d.a, t.a, ::T().k); printf("%d\n", n::g());
  struct Q { T T; int m() { return T.a + 50; } } q; printf("%d %d\n", q.T.a, q.m()); try { throw T(); } catch (T &T) { printf("%d\n", T.a); }
  if (T T{}; T.a) printf("if %d\n", T.a);
}
