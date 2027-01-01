int g(int i, int a, int b) {
  (i | 1) ? a : b;
  (i | 1) ? (void)0 : (void)(1 << 40);
  int r = (i | 1) ? 1 : 1 << 40;
  int s = i | 1 ? 1 : 1 << 40;
  int t = (1) ? 1 : 1 << 40;
  if ((i | 1)) r = 1; else r = 1 << 40;
  if (i | 1) r = 1; else r = 1 << 40;
  while ((i | 1)) { return 1 << 40; }
  return r + s + t;
}
