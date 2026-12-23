#define SHL(a, b) (a << b)
#define DIVZ(a) (a / 0)
#define CMPP(a, b) (a == b)
#define EXC { 1, 2, 3 }
#define STRCMP(a) (a == "x")
#define SHNEG(a) (a << -1)
#define MANYB {{ 1 }}
int f(int a, int b, long *p, int *q, const char *s) {
  int n = SHL(a, 40);
  n += DIVZ(b);
  n += CMPP(p, q);
  int arr[2] = EXC;
  n += STRCMP(s);
  n += SHNEG(a);
  int m = MANYB;
  return n + arr[0] + m;
}
int main(void) { return 0; }
