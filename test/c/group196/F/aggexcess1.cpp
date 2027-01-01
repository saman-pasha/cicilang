struct T { int v; T(int k) : v(k) {} T() : v(-1) {} }; struct P { int a, b; }; struct S { P p; T t; }; struct Q { P p; int c = 4; }; struct M { T a[2]; int k; }; struct N { T a; int b; };
int main() { S s[2] = {1, 2, 3, {4, 5}, 6};
  Q q[1] = {{1, 2}, 3, 4};
  Q r[2] = {1, 2, 3, 4, 5, 6, 7};
  S *n = new S[1]{{1, 2, 3}, 4};
  T t[2] = {1, 2, 3};
  static S g[1] = {{1}, 2};
  static T u[2] = {1, 2, 3};
  T *w = new T[2]{1, 2, 3};
  M m = {{1, 2, 3}, 4};
  T z[2][1] = {{1, 2}, {3}};
  N x = {1, 2, 3};
  N y[1] = {1, 2, 3};
  T k[2] = {1, 2}; N kn = {1, 2}; M km = {{1, 2}, 3}; S ks[2] = {1, 2, 3, {{4, 5}, 6}};
  return 0; }
S h[1] = {1, 2, 3, 4};
T i[2] = {1, 2, 3};
struct D { T a[2] = {1, 2, 3}; } d;
