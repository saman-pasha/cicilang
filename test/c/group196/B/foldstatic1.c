int h[__builtin_popcount(255u) + 1];
int main(void) { const int n = 2; static int a[n]; static int b[n + 1]; static int c[n * __builtin_ctz(8u)]; int d[n]; d[0] = 0; return a[0] + b[0] + c[0] + h[0] + d[0]; }
struct S { int a; };
extern const struct S ks;
int k[(int)(2.5 * 2)];
