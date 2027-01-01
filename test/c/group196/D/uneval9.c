int g(int i) {
  int a[sizeof(i++)];
  struct { int b[sizeof(i++)]; } s;
  switch (i) { case sizeof(i++): return 1; }
  static int k = sizeof(i++);
  return a[0] = s.b[0] = k;
}
int q; int z = sizeof(q++);
