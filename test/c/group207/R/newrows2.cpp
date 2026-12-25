// NEW ARRAYS OF ARRAYS OF OBJECTS (1.6.219)
extern "C" int printf(const char *, ...);
static int live = 0;
struct S { int v; S() : v(3) { live++; } S(int x) : v(x) { live++; } ~S() { live--; } };
struct T { int a, b; };
struct D { int k = 9; };
typedef S A2[2];
typedef A2 A32[3];
template <class U> int t() { U *p = new U[2]; int r = live; delete[] p; return r; }
int n = 3;
int main() {
  S (*a)[2] = new S[n][2]; printf("%d %d\n", live, a[2][1].v); delete[] a; printf("%d\n", live);
  S (*b)[2][3] = new S[n][2][3]; printf("%d %d\n", live, b[2][1][2].v); delete[] b; printf("%d\n", live);
  S (*c)[2] = new S[2][2]{{1, 2}, {3, 4}}; printf("%d %d %d\n", live, c[0][1].v, c[1][0].v); delete[] c; printf("%d\n", live);
  S (*d)[2] = new S[n][2](); printf("%d %d\n", live, d[2][1].v); delete[] d; printf("%d\n", live);
  A2 *e = new A2[n]; printf("%d\n", live); delete[] e; printf("%d\n", live);
  S (*f)[2] = new A32; printf("%d\n", live); delete[] f; printf("%d\n", live);
  printf("%d\n", t<A2>()); printf("%d\n", live);
  D (*g)[2] = new D[n][2]; printf("%d\n", g[2][1].k); delete[] g;
  T (*i)[2] = new T[2][2]{{{1, 2}, {3, 4}}, {{5, 6}, {7, 8}}}; printf("%d %d\n", i[1][0].a, i[1][1].b); delete[] i;
  int (*j)[2] = new int[2][2]{{1, 2}, {3, 4}}; printf("%d\n", j[1][0]); delete[] j;
  int (*k)[2] = new int[n][2](); printf("%d\n", k[2][1]); delete[] k;
  auto l = new S[2][2]; printf("%d\n", l[1][1].v); delete[] l; printf("%d\n", live);
  return 0;
}
