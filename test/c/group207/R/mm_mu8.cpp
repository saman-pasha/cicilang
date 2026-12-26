extern "C" int printf(const char *, ...);
struct T { int v; T(int v = 0) : v(v) { printf("T%d ", v); } ~T() { printf("~T%d ", v); } };
template <class X> int g(X x) { union W { X x; char c[2]; W(X x) : x(x) {} int m() { return c[0]; } }; W w(x); return w.m() + (int) sizeof(W) * 100; }
int main() { union U { int i; char c[8]; int d() { return c[0] + c[1]; } }; U u; u.i = 0x0102; printf("%d %d\n", (int) sizeof u, u.d()); union { long l; short s; int e() { return s; } } an; an.l = 77; printf("%d %d\n", (int) sizeof an, an.e());
  typedef union { int x; char y; int d() { return y; } } TU; TU tu; tu.x = 65; printf("%d %d\n", (int) sizeof(TU), tu.d()); printf("%d %d\n", g(7), g((short) 9)); auto l = [] { union Z { int a; T t; Z() : t(5) {} ~Z() { t.~T(); } } z; return z.t.v; }; printf("%d\n", l());
  union D { int q = 9; T t; D() {} ~D() {} } d; printf("%d\n", d.q); struct K { union { int a; T t; }; K() : a(1) {} ~K() {} } k; printf("%d %d\n", k.a, (int) sizeof(K)); union V { T t; int a; V(int z) : a(z) {} V(const V &o) : a(o.a + 1) {} ~V() {} }; V v(4), v2 = v; printf("%d %d\n", v.a, v2.a); }
