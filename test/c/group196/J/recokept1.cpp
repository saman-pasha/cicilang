// what the rules of a literal's candidate, a pointer to a member, a value's member and a size keep (1.6.214)
extern "C" int printf(const char *, ...);
int f(char *, int) { return 1; }
int f(const char *, long) { return 2; }
struct S { int a[3]; int m() const { return a[0]; } int n(int k) { return a[1] + k; } S &self() { return *this; } };
struct D : S { int z; };
S mk(int k) { return S{{k, k + 1, k + 2}}; }
template <class T> struct Q { T v; Q(T a) : v(a) {} int sz() { enum { V = sizeof(T) }; return V; } friend T tf(Q q) { return q.v + q.p; } private: T p = 5; };
template <class T> T priv(T t) { enum { V = sizeof(t) }; return t + V; }
struct F { int bf : 5; int w; };
const int kc{};
struct Sz { int m() { return (int)sizeof(Sz); } char c[4]; int k = (int)sizeof(Sz); Sz *p[sizeof(Sz *) / 8]; };
int main() {
  int S::*pd = nullptr; int (S::*pm)() const = &S::m; int (S::*pn)(int) = &S::n; int (D::*dn)(int) = &S::n;
  D d; d.a[0] = 7; d.a[1] = 8; d.z = 1; D *pp = &d; const S &cr = d;
  int x = 4; auto l = [] { int y = 0; return (int)(sizeof(y) + alignof(int) + noexcept(y)); };
  mk(3).self().a[0] = 9; int e = mk(5).a[1];
  F b = {3, 4}; const char *s = "abcdef", *t = s + 4; long df = t - s; int *np = 0; int *nq = &x; np = nq - (nq - &x);
  Q<int> q{2}; Q<double> qd{1.5};
  printf("%d %d %d %d %d %d\n", f("a", 1), f("a", 1L), pd == nullptr, (d.*pm)(), (pp->*dn)(2), (cr.*pm)());
  printf("%d %d %ld %d %d %d %d\n", l(), e, df, *np, (int)sizeof(b.w), (int)sizeof(+b.bf), kc);
  printf("%d %d %d %.1f %d %d\n", q.sz(), qd.sz(), tf(q), tf(qd), priv(3), (d.*pn)(1));
  Sz z; printf("%d %d %d\n", z.m() == (int)sizeof(Sz), z.k == (int)sizeof(Sz), (int)sizeof(z.p) / 8);
  return 0; }
