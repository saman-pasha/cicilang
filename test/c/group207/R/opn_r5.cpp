extern "C" int printf(const char *, ...);
struct A1 { struct V1 { int k, j; }; static int f() { V1 s[] = {1, 2, 3, 4}; int n[sizeof(s) / sizeof(s[0])]; enum { K1 = sizeof(s) }; static_assert(sizeof(s) == 16, ""); int t = 0; for (auto &x : s) t += x.j; switch (16) { case sizeof(s): t += 100; } return t + sizeof(n) + K1; } };
int go1() { printf("%d\n", A1::f()); return 0; }
struct A2 { struct V2 { int k, j; }; };
A2::V2 g2[] = {1, 2, 3, 4}; static A2::V2 h2[] = {1, 2, 3, 4, 5, 6}; const A2::V2 c2[] = {1, 2, 3, 4};
int m2[sizeof(g2) / sizeof(g2[0])]; enum { K2 = sizeof(h2) }; template <int N> struct T2 { static const int v = N; };
int go2() { static A2::V2 s[] = {1, 2, 3, 4}; A2::V2 l[] = {{1, 2}, 3, 4}; printf("%d %d %d %d %d %d %d\n", (int)sizeof(g2), (int)sizeof(m2), (int)K2, T2<sizeof(h2) / sizeof(h2[0])>::v, (int)sizeof(s), (int)sizeof(l), (int)sizeof(c2)); int t = 0; for (const A2::V2 &x : c2) t += x.j; for (auto x : h2) t += x.k * 10; for (auto &x : l) t += x.j * 1000; for (auto &x : s) t += x.j * 10000; printf("%d\n", t); return 0; }
namespace n3 { struct V3 { int k, j, l; }; } struct V3 { int k, j; };
struct Q3 { static const V3 s3[]; static constexpr n3::V3 t[] = {1, 2, 3, 4, 5, 6}; int u() { return sizeof(t); } V3 m[2] = {1, 2, 3, 4}; };
const V3 Q3::s3[] = {1, 2, 3, 4};
int go3() { Q3 q; n3::V3 a[] = {1, 2, 3, 4, 5, 6}; V3 b[] = {1, 2, 3, 4, 5, 6}; printf("%d %d %d %d %d\n3", (int)sizeof(a), (int)sizeof(b), q.u(), (int)sizeof(Q3::t), q.m[1].k); V3 *p = new V3[2]{1, 2, 3, 4}; printf("%d %d\n3", p[1].k, Q3::s3[1].j); delete[] p; V3 z[][2] = {1, 2, 3, 4, 5, 6, 7, 8}; printf("%d\n3", (int)sizeof(z)); return 0; }
struct A4 { struct V4 { int k, j; }; template <class T> static int g(T (&r)[2]) { return sizeof(r); } template <class T, int N> static int h(T (&r)[N]) { return N; } int f() { V4 s[] = {1, 2, 3, 4}; auto l = [&] { return sizeof(s) / sizeof(s[0]); }; return g(s) + h(s) * 100 + l() * 1000; } };
int go4() { A4 a; printf("%d\n", a.f()); return 0; }
struct A5 { struct V5 { int k; struct W5 { int a, b; } w; }; static int f() { V5 s[] = {1, 2, 3, 4, 5, 6}; V5::W5 w[] = {1, 2, 3, 4}; typedef V5 X5; X5 x[] = {1, 2, 3}; using Y = V5::W5; Y y[] = {1, 2}; const V5 cs[] = {1, 2, 3}; return sizeof(s) + 100 * sizeof(w) + 10000 * sizeof(x) + 1000000 * sizeof(y) + sizeof(cs); } };
int go5() { printf("%d\n", A5::f()); A5::V5::W5 w[] = {1, 2, 3, 4}; typedef A5::V5 B5; B5 b[] = {1, 2, 3, 4, 5, 6}; printf("%d %d\n", (int)sizeof(w), (int)sizeof(b)); return 0; }
struct V6 { int k, j; };
struct Q6 { V6 m[2] = {1, 2, 3, 4}; };
int go6() { Q6 q; printf("%d\n", q.m[1].k); return 0; }
struct V7 { int k, j; };
int go7() { V7 *p = new V7[2]{1, 2, 3, 4}; printf("%d\n", p[1].k); delete[] p; return 0; }
struct V8 { int k, j; };
int go8() { V8 z[][2] = {1, 2, 3, 4, 5, 6, 7, 8}; printf("%d\n", (int)sizeof(z)); return 0; }
struct V9 { int k, j; };
struct Q9 { static const V9 s9[]; static constexpr V9 t[] = {1, 2, 3, 4, 5, 6}; int u() { return sizeof(t); } };
const V9 Q9::s9[] = {1, 2, 3, 4};
int go9() { Q9 q; printf("%d %d %d\n", q.u(), (int)sizeof(Q9::t), Q9::s9[1].j); return 0; }
namespace n10 { struct V10 { int k, j, l; }; } struct V10 { int k, j; };
struct Q10 { static constexpr n10::V10 t[] = {1, 2, 3, 4, 5, 6}; int u() { return sizeof(t); } };
int go10() { Q10 q; printf("%d %d\n10", q.u(), (int)sizeof(Q10::t)); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
}
