#include <stdio.h>
#include <stddef.h>
#include <limits.h>
#include <float.h>
#include <stdint.h>
enum e { A = 3, B }; enum small : unsigned char { S1 = 200 };
struct P { int x; double y; char name[4]; const char *s; struct { unsigned char r, g; } in; int arr[3]; };
constexpr int N = 4; constexpr int M = N * 2 + B; constexpr unsigned char U = 255; constexpr signed char C = -128; constexpr float F = 0.5; constexpr double D = 0.1; constexpr float FF = 0.1f; constexpr long double LD = 0.1L; constexpr double FromInt = 3; constexpr float Big = 1 << 24;
constexpr int64_t W = INT64_MIN; constexpr uint64_t UW = UINT64_MAX; constexpr size_t Z = sizeof(int) * N; constexpr void *V = nullptr; constexpr char *K = 0; constexpr int *Q = NULL; constexpr int *Q2 = (int *) 0; constexpr bool T = true, T1 = 1, T0 = 0; constexpr enum e E = B; constexpr enum small ES = S1;
constexpr int A1[] = { 1, 2, [5] = N }; constexpr char STR[] = "hello"; constexpr char S5[5] = "hello"; constexpr struct P PP = { 1, 2, "abc", nullptr, { 1, 255 }, { 1 } }; constexpr unsigned X = -1u; constexpr unsigned H = 0xffffffff; constexpr char ch = 'a'; constexpr int neg = ~0; constexpr int sh = 1 << 30; constexpr unsigned long long ull = ~0ULL; constexpr long l = INT_MAX + 1L;
constexpr double inf = 1e308 * 10; constexpr float fm = FLT_MAX; constexpr int cond = N > 3 ? 7 : 8; constexpr int castd = (int) 3.9; constexpr int m1 = PP.x; constexpr int dead = 1 ? 2 : 1 / 0; constexpr int szn = sizeof(struct P); constexpr int offs = offsetof(struct P, y); constexpr auto au = 2.5; static constexpr int si = N; constexpr static int sj = N; const constexpr int sk = 1;
int arr[N]; static_assert(N == 4); static_assert(M == 12);
int f(int n) { constexpr int a = 3, b = a + 1; constexpr double d = a / 2.0; static constexpr int s[] = { a, b }; constexpr struct P p = { .x = b, .y = d }; constexpr char *np = nullptr; int v[b] = { 0 }; switch (n) { case a: return s[1]; case b: return p.x + v[0]; } for (constexpr int i = 1; n < i; n++) ; register constexpr int r = 2; constexpr int big = N; return a + b + (np == nullptr) + r + big; }
int g(nullptr_t n) { nullptr_t m = n, k = 0, z = nullptr; int *p = m; bool b = p; p = n; if (m == nullptr && p == n && n == 0) return b; return k == z; }
int main(void) { int q[N] = { }; printf("%d %d %d %d %g %g %g %Lg %g %g\n", N, M, U, C, F, D, FF, LD, FromInt, Big); printf("%lld %llu %zu %d %d %d %d %d\n", (long long) W, (unsigned long long) UW, Z, V == 0, K == Q, T, T1 + T0, E + ES); printf("%d %s %.5s %d %g %s %d %d %u %u %c %d %d %llu %ld\n", A1[5], STR, S5, PP.x, PP.y, PP.name, PP.in.g, PP.arr[0], X, H, ch, neg, sh, ull, l); printf("%g %g %d %d %d %d %d %d %g %d %d %d\n", inf, fm, cond, castd, m1, dead, szn, offs, au, si, sj, sk); printf("%d %d %d %d %d\n", f(3), f(4), f(0), g(nullptr), q[1]); return 0; }
constexpr double gd = 1.5; constexpr struct P gp = { 1, 2 };
int cxk(int n) {
  constexpr double d = 3 / 2.0;
  constexpr double e = d;
  constexpr struct P p = { .x = 1, .y = d };
  constexpr struct P q = { 1, gd };
  constexpr double g = gd * 2;
  constexpr int k = p.x;
  constexpr int k2 = gp.x;
  constexpr double k3 = p.y;
  constexpr int a[2] = { 1, 2 }; constexpr int k4 = a[1];
  return n;
}
