// NEW OF AN ARRAY TYPE BY ITS NAME (1.6.219)
extern "C" int printf(const char *, ...);
static int live = 0;
struct S { int v; S() : v(3) { live++; } ~S() { live--; } };
typedef S A2[2];
typedef int I3[3];
int main() {
  S (*pp)[2] = new S[3][2];
  printf("%d\n", live);
  delete[] pp;
  printf("%d\n", live);
  S *q = new A2;
  printf("%d %d\n", live, q[1].v);
  delete[] q;
  int *r = new I3{1, 2, 3};
  printf("%d %d\n", live, r[0] + r[1] + r[2]);
  delete[] r;
  int *s = new I3();
  printf("%d\n", s[0] + s[1] + s[2]);
  delete[] s;
  auto t = new I3{4};
  printf("%d\n", t[0] + t[1]);
  delete[] t;
  I3 *u = new I3[2];
  u[1][2] = 7;
  printf("%d\n", u[1][2]);
  delete[] u;
  int *w = new (int[2]);
  w[1] = 5; printf("%d\n", w[1]);
  delete[] w;
  return 0;
}
