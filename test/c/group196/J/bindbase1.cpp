extern "C" int printf(const char *, ...);
struct B { int a; int z; }; struct D2 : B { }; struct D5 : D2 { static int q; int f() { return 1; } typedef int I; }; struct V : B { virtual int h() { return 2; } };
struct Bf { int a : 3; int : 2; int b; }; struct E1 { }; struct D6 : E1, D2 { };
class C { public: int a; double b; friend void g(); };
class P { int a, b; public: P() : a(5), b(6) { } friend int pf(P p); int m() { auto [x, y] = *this; return x * 10 + y; } };
int pf(P p) { auto [x, y] = p; return x + y; }
int main() {
  D2 d; d.a = 1; d.z = 2; auto [a1, a2] = d; printf("%d %d\n", a1, a2);
  D5 e; e.a = 3; e.z = 4; const auto &[b1, b2] = e; printf("%d %d %d\n", b1, b2, &b1 == &e.a);
  V v; v.a = 5; v.z = 6; auto &[c1, c2] = v; c1 = 9; printf("%d %d\n", v.a, c2);
  Bf f = { 1, 2 }; auto [d1, d2] = f; printf("%d %d\n", d1, d2);
  D6 g; g.a = 7; g.z = 8; auto [e1, e2] = g; printf("%d %d\n", e1, e2);
  C c; c.a = 1; c.b = 2.5; auto [f1, f2] = c; printf("%d %g\n", f1, f2);
  P p; printf("%d %d\n", pf(p), p.m());
  int m[2][2] = { { 1, 2 }, { 3, 4 } }; for (auto &[q, r] : m) q += r; printf("%d %d\n", m[0][0], m[1][0]);
  D5 arr[2]; arr[0].a = 1; arr[0].z = 2; arr[1].a = 3; arr[1].z = 4; int s = 0; for (auto [q, r] : arr) s += q * r; printf("%d\n", s);
}
