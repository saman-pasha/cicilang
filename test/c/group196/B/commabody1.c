#define SH(x) (#x, x + 1)
#define SI(x) ("a", x + 1)
#define SJ(x) (3, x + 1)
#define SK(x) (x, 1)
#define SL(x, y) ((x) == 3, (y))
#define SM (n, 2)
int f(int *q) {
  int n = SH(q[0]);
  n += SJ(2);
  n += SK(q[0]);
  n += SI(2);
  n += SL(n, 4);
  n += SM;
  SH(q[0]);
  SI(q[0]);
  SJ(q[0]);
  SK(q[0]);
  SL(q[0], n);
  return n;
}
int main(void) { return 0; }
