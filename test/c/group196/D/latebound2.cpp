#include <cstdio>
constexpr int f(int a) { return a + 1; }
constexpr int g(int n) { int s = 0; for (int i = 0; i < n; i++) s += i; return s; }
struct P1 { int a[f(2)]; char b[g(4)]; };
struct D : P1 { int c[f(0)]; static constexpr int z = g(3); short q[z]; };
template <int N> struct T { static constexpr int k = f(N); int a[k]; int b[f(k)]; };
struct O { struct In { static constexpr int m = f(1); int v[m][f(2)]; }; In i[f(1)]; static constexpr int w = In::m; char t[w]; };
class Q { static constexpr int n = f(6); int a[n]; public: Q() { for (int i = 0; i < n; i++) a[i] = i; } int s() const { int r = 0; for (int x : a) r += x; return r; } };
int gl[sizeof(D)]; struct E2 { char c[sizeof(P1)]; int d[f(1)]; };
union U { int a[f(3)]; char c; };
namespace n { constexpr int h() { return 9; } struct S { char a[h()]; static constexpr int y = h(); char b[y]; }; }
int main() { struct L { int a[f(3)]; }; Q q; D d; d.q[2] = 5; d.c[0] = 6; d.b[5] = 7;
  printf("%d %d %d %d %d %d\n", (int) sizeof(P1), (int) sizeof(D), (int) sizeof(T<3>), (int) sizeof(O), (int) sizeof(Q), q.s());
  printf("%d %d %d %d %d %d %d %d\n", (int) sizeof gl, (int) sizeof(E2), (int) sizeof(U), (int) sizeof(n::S), (int) sizeof(L), d.q[2], d.c[0], d.b[5]); }
