int f(const int x, int a[3], int (*g)(int)); int f2(int x, const int *a);
int h(int a[2]) { return a[0]; }
int main(void) { int (*p)(int, int *, int (*)(int)) = 0; p = f; int (*q)(int, const int *) = f2; int (*r)(const int *) = h; int (*s)(int (*)[2]) = h; int (*t)(long *) = h;
  return _Generic(h, int (*)(int *): 1, default: 0) + _Generic(&h, int (*)(int [7]): 1, default: 0) + (p == f) + (q == f2) + (r == s) + (t == 0); }
int f(int x, int *a, int (*g)(int)) { return x + a[0] + g(1); } int f2(const int x, const int a[]) { return x + a[0]; }
