typedef int row[3]; typedef int cb(int);
int k1(const int x) { return x; } int k2(int *const p) { return *p; } int k3(int *restrict p, const char *const s) { return *p + *s; } int k4(row r) { return r[0]; } int k5(cb f) { return f(1); }
int k6(int m[2][3]) { return m[0][0]; } int k7(int n, int a[n]) { return a[0]; } int k8(int a[static 2]) { return a[0]; } int k9(const int a[const 3]) { return a[0]; } int k10(row *p) { return p[0][0]; }
struct O { int (*k)(int *); int (*c)(int (*)(int)); };
int take(int (*f)(int *), int *p) { return f(p); }
int main(void) {
  int (*a1)(int) = k1; int (*a2)(int *) = k2; int (*a3)(int *, const char *) = k3; int (*a4)(int *) = k4; int (*a5)(int (*)(int)) = k5; int (*a6)(int (*)[3]) = k6; int (*a7)(int, int *) = k7; int (*a8)(int *) = k8; int (*a9)(const int *) = k9;
  int (*b1)(const int) = k1; int (*b2)(row) = k4; int (*b3)(int [5]) = k4; int (*b4)(int [][3]) = k6; int (*b5)(int [][3]) = k10;
  struct O o = { k4, k5 }; o.k = k8; int x[2] = { 1, 2 }; int r = take(k4, x) + take(k8, x); int (*z)(int *) = r > 1 ? k4 : k8; return a1 == b1 && a4 == b2 && b3 && b4 && b5 && a2 && a3 && a5 && a6 && a7 && a8 && a9 && z == k8; }
