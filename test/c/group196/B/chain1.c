#define LT(a, b) (a < b)
#define LT3(a, b, c) (a < b < c)
#define ID(x) x
#define OP <
int f(int a, int b, int c, double d, int *p, int *q) {
  int r = 0;
  r += a < b < c;
  r += a < b > c;
  r += a <= b >= c;
  r += a < b == c;
  r += (a < b) < c;
  r += a < (b < c);
  r += a < b < c < d;
  r += d < 1 < 2;
  r += p < q < 1;
  r += LT(a, b) < c;
  r += LT3(a, b, c);
  r += ID(a < b < c);
  r += ID(a < b) < c;
  r += a < b OP c;
  r += 1 < 2 < 3;
  r += a < b < 5;
  if (a < b < c) r++;
  r += a
    < b
    < c;
  r += a < b < c ? 1 : 2;
  return r;
}
int g[(1 < 2) < 3];
enum { E = 3 > 2 > 1 };
int main(void) { return 0; }
