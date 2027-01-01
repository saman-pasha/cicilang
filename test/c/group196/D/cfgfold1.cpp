int g(int i, int a, int b) {
  int r;
  int s = i | 1 ? 1 : 1 << 40;
  if (i | 1) r = 1; else r = 1 << 40;
  if (i * 0) r = 1 << 40;
  if (i & 0) r = 1 << 41;
  if ((i | 1) && 1) r = 2; else r = 1 << 42;
  if ((i & 7) == 9) r = 1 << 43;
  if (i < 3 && i > 5) r = 1 << 44;
  return r + s;
}
