int n = 3; const int k = 4; constexpr int kk = 5; enum { E = 3 };
template <int N> int g() { static int a[N]; return a[0]; }
void f(int p) {
  static int c[n];
  extern int d[p];
  static int e[k]; static int e2[kk * 2]; static int e3[E]; static int e4[sizeof(n)];
  const int l = 3; static int e5[l]; static int e6[l + n];
  g<3>();
  const int &r = n; static int q[p + 1];
}
