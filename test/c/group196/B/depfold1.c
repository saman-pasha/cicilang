struct M { int o __attribute__((deprecated)); int n; };
int sz(int a[sizeof(((struct M *)0)->o)]);
int sy(int n, int a[sizeof(((struct M *)0)->o)]) { return a[0]; }
enum { K __attribute__((deprecated)) = 3 };
int g[K];
extern int h[K + 1][2];
struct B { int f : K; int z[K]; _Static_assert(K, "y"); };
_Static_assert(K == 3, "x");
_Alignas(K + 5) int al;
int main(void) {
  int a[K];
  int n = 2;
  int v[n];
  (void)sizeof(int[K]);
  a[0] = v[0] = 1;
  return a[0];
}
__attribute__((deprecated)) int dd(void) {
  int a[K];
  __typeof__(a[K - 1]) b = 1;
  a[0] = b;
  return a[0];
}
enum E { E1 = K, E2 = K
  + E1 };
