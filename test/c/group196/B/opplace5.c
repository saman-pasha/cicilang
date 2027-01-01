#define ID(x) x
int f(int a, int b, unsigned char c, const char *s, int *p, long *q) {
  int n = a
    / 0;
  n += a
    + (b
       << 40);
  n += a <<
    -1;
  if (a ||
      c > 300)
    n++;
  n += p
    == q;
  n += s
    ==
    "x";
  n = a / 0 + b % 0 + b / 0;
  n = (a << 33) + (b >> 34);
  n += a + a / 0; n += b / 0;
  if (a &&
      5) n++;
  if (a
     == a) n++;
  return n;
}
int main(void) { return 0; }
