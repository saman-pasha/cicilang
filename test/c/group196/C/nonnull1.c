#define NUL ((void *)0)
int f(int *p, int *q) __attribute__((nonnull));
int f2(int *p, int a, int *q) __attribute__((nonnull(1, 3)));
int f3(int *p __attribute__((nonnull)), int *q);
int *g(void) __attribute__((returns_nonnull));
int *g(void) { return 0; }
int *g2(int a) __attribute__((returns_nonnull));
int *g2(int a) { if (a) return NUL; return (int *)0; }
int v(int a, ...) __attribute__((sentinel));
int v2(int a, ...) __attribute__((sentinel(1)));
int w(int *p, int *q) __attribute__((nonnull));
int w(int *p, int *q) {
  if (p) q = 0;
  if (!p) return 1;
  if (q == 0) return 2;
  if (p != 0 && 0 == p) return 3;
  p = 0;
  if (p) return 4;
  while (p == NUL) p++;
  return p ? 1 : 2; }
int w2(int *p __attribute__((nonnull)), int *q) { return p == NUL || q == NUL; }
int w3(int *p) { return p == 0; }
int main(void) {
  int x; int *y = 0;
  f(&x, 0);
  f(0, NUL);
  f2(0, 0, &x);
  f2(&x, 0, (int *)0);
  f3(0, 0);
  f(y, &x);
  if (0) f(0, 0);
  sizeof(f(0, 0));
  v(1, 2);
  v(1, &x, NUL);
  v(1, 0);
  v(1);
  v2(1, NUL, 2);
  v2(1, 2, NUL);
  v2(1, 2);
  v(1, (char *)0);
  f(x ? 0 : &x, &x);
  return 0; }
void h(int *p) __attribute__((nonnull));
void h2(void) { h(0); void (*q)(int *) = h; q(0); }
int f_this(int *this) __attribute__((nonnull));
int z_this(void) { return f_this(0); }
