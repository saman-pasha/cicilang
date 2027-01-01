/* C23 constexpr objects as bounds, widths and cases (1.6.196) */
constexpr int n = 3; const int m = 3;
int a[n]; int b[m]; struct S { int c[n]; int d : n; };
enum { E = n, F = m };
_Static_assert(n == 3); _Static_assert(m == 3);
int f(int x) { constexpr int k = 2; static int t[k]; int u[k]; switch (x) { case n: return 1; case k: return 2; } return t[0] + u[0]; }
