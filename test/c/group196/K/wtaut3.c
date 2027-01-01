int f2(int x) { int u;
  if (x) u = 1;
  int r = x > 9 && x < 4;
  return r + u; }
int f5(int x) {
  if (x > 5) x = x > 9 && x < 4;
  else f5(x);
  f5(x); return x > 7 && x < 1; }
