int abs(int);
int *p; unsigned u; int i;
int g(void) {
  int a = sizeof(1 == 2 == 3);
  a += sizeof(i < 0u);
  a += sizeof(u < 0);
  a += sizeof(1 << 40);
  a += sizeof(i / 0);
  a += sizeof(i & 1 == 2);
  a += sizeof(i == i);
  a += sizeof((char)300);
  a += sizeof("a" + i);
  a += sizeof(p == 1);
  a += sizeof(!i == 2);
  a += sizeof(int[3 > 2 > 1 ? 1 : 2]);
  a += sizeof(abs(u));
  a += sizeof(i || 2);
  a += sizeof(&i == 0);
  a += _Alignof(int[2]);
  a += sizeof((i, 3));
  a += sizeof(i ? 1 : 2.0 < 1);
  a += sizeof(__builtin_strcmp("a", 0));
  __typeof__(i / 0) q = 1;
  a += _Generic(u < 0, int : 1);
  return a + q;
}
