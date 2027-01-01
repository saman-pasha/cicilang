int g(int i) {
  int r = 0;
  while (i | 1) { r++; if (r > 3) return r; }
  r = 1 << 40;
  return r;
}
int h(int i) {
  int r = 0;
  for (; i | 1; ) r++;
  r = 1 << 40;
  return r;
}
int k(int i) {
  int r = 0;
  do r++; while (i | 1);
  r = 1 << 40;
  return r;
}
int m(int i) {
  int r = 0;
  while (1) { r++; }
  r = 1 << 40;
  return r;
}
int n(int i) {
  int r = 0;
  while (i * 0 == 0 || i | 1) { if (r++ > 3) break; }
  r = 1 << 40;
  return r;
}
