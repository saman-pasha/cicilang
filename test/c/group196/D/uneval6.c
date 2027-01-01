int abs(int);
int *p; unsigned u; int i;
int g(void) {
  int a = sizeof(i & 1 == 2);
  a += sizeof("a" + i);
  a += sizeof(p == 1);
  a += sizeof(!i == 2);
  a += sizeof(abs(u));
  a += sizeof(i || 2);
  a += sizeof(&i == 0);
  return a;
}
int h(void) {
  __typeof__(i || 2) q = 1;
  int r = _Generic(i || 2, int : 1);
  r += sizeof(i = 1.5);
  r += sizeof(i == 1.5f);
  return q + r;
}
