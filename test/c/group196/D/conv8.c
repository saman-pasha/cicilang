int g(int i, _Bool b) {
  int e = i ? 1.5 : 2;
  char c = i ? 300 : 1;
  float f = 16777217;
  b = i ? 1.5 : 2.5;
  unsigned char u = i ? 256 : -1;
  short s = (i, 70000);
  return e + c + (int)f + b + u + s;
}
int bl1 = !0.5; int bl2 = 1.5 && 0; _Bool bl3 = 0.5;
