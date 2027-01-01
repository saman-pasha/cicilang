/* commas whose left operand has no effect in the constants that the read folds, and comparisons beside them (1.6.184) */
int a1[(1, 2)];
int a2[((void)0, 2)];
int a3[(1, 2, 3)];
int a4[((1, 2), 3)];
int g = (3, 4);
void f(void) { static int s[(5, 6)]; int x = (7, 8); (void)x; (void)s; }
enum { E1 = (1, 2) };
_Static_assert((1, 1), "x");
struct S { int m[(1, 3)]; int w : (1, 3); };
int h(void);
enum { E2 = (h, 1) };
int k = (1 == 1, 2);
int l = (1 < 2, 3);
int m = (1 != 2, 3);
int n[(2 >= 1, 4)];
int o = (1 + 2 == 3, 4);
int p = (-1, 2);
int c2[(sizeof(int), 2)];
int r(int x) {
  int v[(1, 2)];
  switch (x) { case (1, 2): return 1; }
  v[0] = 0;
  return _Alignof(int[(1, 2)]) + sizeof(int[(3, 4)]) + v[0];
}
void t(void) {
  int x = (7, 8);
  int y = 300000000000;
  static int u[(5, 6)];
  (void)x; (void)y; (void)u;
}
int __attribute__((aligned((1, 8)))) al;
int main(void) { return 0; }
