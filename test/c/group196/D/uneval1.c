int i, a[3]; const char *s;
int g(void) {
  int r = sizeof(a + 1);
  r += sizeof(a - 1);
  r += sizeof(1 + a);
  r += sizeof("ab" + 1);
  r += sizeof(s + 1);
  r += sizeof(i ? a : a);
  r += sizeof((a + 1));
  r += sizeof(a + 1 + 1);
  r += sizeof((int *)(a + 1));
  r += sizeof(i, a);
  r += sizeof a + 1;
  r += sizeof(a - a);
  r += _Alignof(a + 1);
  return r;
}
