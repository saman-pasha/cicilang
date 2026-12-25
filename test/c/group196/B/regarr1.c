int fr(void) {
  register int a[2];
  a[0] = 1;
  return 0;
}
int fr2(void) {
  register struct { int b[2]; int c; } s;
  s.c = 2;
  int *q = &s.c;
  return s.c;
}
int fr3(void) {
  register struct { int b[2]; int c; } s;
  s.c = 2;
  return s.b[0];
}
int g(int *);
int fr4(void) {
  register int a[2];
  return g(a) + sizeof a;
}
int fr5(void) {
  register int a[2], b = 3, *p = 0;
  { int a[2]; a[0] = 1; b = a[0]; }
  p[0] = 1; *p = 2;
  return b + sizeof(a) / sizeof(a[0]);
}
int fr6(void) {
  register int a[2];
  __typeof__(a) b = {1, 2};
  return b[0] + (int)sizeof(a) + _Alignof(a);
}
