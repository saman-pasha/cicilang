int q; int a[3];
__typeof__(q++) z1;
__typeof__(q || 2) z2;
int f(int i, int n, int (*p)[n]) {
  __typeof__(i++) x = 1;
  __typeof__(i & 1 == 2) y = 1;
  __typeof__(i || 2) *w = 0;
  __typeof__(a + 1) v = 0;
  struct T { __typeof__(i++) m; } t;
  int r = (__typeof__(i++))2;
  r += sizeof(__typeof__(i++));
  r += _Alignof(__typeof__(i || 2));
  t.m = _Generic(i || 2, int : 1);
  r += _Generic(i & 1 == 2, int : 1);
  r += _Generic(a + 1, int * : 1);
  r += _Generic(sizeof(i++), default : 1);
  __auto_type s = sizeof(i++);
  r += sizeof(p[i++]);
  return x + y + r + t.m + !w + !v + s;
}
