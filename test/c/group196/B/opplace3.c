#define LT(a, b) (!a < b)
#define EQU(a, b) a == b
#define BIG 5
int f(int n, _Bool b, unsigned u, unsigned char c) {
  int r = LT(n, 5);
  r += !n < BIG;
  r += (b == BIG);
  if (EQU(c, 300)) r++;
  if (u < 0) r++;
  if (EQU(u, -1)) r++;
  return r;
}
