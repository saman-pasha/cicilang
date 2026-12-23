/* the words of the items of a file's and a static object's initializer list (1.6.196) */
int t[] = { (1, 2),
  3 && 4, 5 };
struct R { int a; double d; int b[2]; } r = { (1, 2), 1.5, { (3, 4),
  1 || 2 } };
struct R rs[] = { { .a = (1, 2) }, { 1, 2.0, { [1] = 1 << 2 + 1 } } };
int f(void) { static int u[] = { (1, 2), 3 && 4 }; int v[] = { (1, 2), 3 && 4 }; return u[0] + v[0]; }
int *p = (int []){ (1, 2), 1 << 2 + 1 };
double d[] = { (1.5, 2.5), 1 << 1 + 1 };
int t2[] = { (0, 1.5),
  (0, 1), 2.5 };
int j = (0, 1.5);
int k = 1.5, l2 = (1, 2);
int al[] = { _Alignof(k), 1 };
int g2(void) { int v[] = { (1, 2) }; static int u[] = { 3, _Alignof(v), (4, 5) }; return v[0] + u[0]; }
