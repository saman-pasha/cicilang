// an enumeration promotes to the first of int, unsigned int and long that holds its values (1.6.214; [conv.prom]/3)
enum V { V0 = 5, V1 = 0xFFFFFFFF }; enum W { W0 = -1, W1 = 0x7FFFFFFF }; enum X { X0, X1 = 0x100000000LL }; enum Y { Y0, Y1 }; enum Z { Z0 = -1, Z1 = 0x100000000LL };
int f(V v, W w, X x, Y y, Z z, int i, unsigned u, long l, unsigned long ul) {
  int r = 0;
  r += (v > i);
  r += (w > i);
  r += (x > i);
  r += (y > i);
  r += (z > i);
  r += (v > u);
  r += (w > u);
  r += (x > u);
  r += (y > u);
  r += (z > u);
  r += (v > l);
  r += (x > l);
  r += (x > ul);
  r += (z > ul);
  return r;
}
