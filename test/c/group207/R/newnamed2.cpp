// A TYPE-ID IN PARENTHESES AFTER NEW (1.6.219)
extern "C" int printf(const char *, ...);
void *operator new(unsigned long, void *p) noexcept { return p; }
struct S { int v; S(int x = 4) : v(x) {} };
typedef int I3[3];
int main() {
  alignas(8) char buf[64];
  int *w = new (int[2]); w[1] = 5; printf("%d\n", w[1]); delete[] w;
  int *x = new (int)(7); printf("%d\n", *x); delete x;
  S *s = new (buf) (S)(1); printf("%d\n", s->v);
  S *t = new (buf) S(2); printf("%d\n", t->v);
  S *u = new (S); printf("%d\n", u->v); delete u;
  auto y = new I3{4, 5}; int *z = y; printf("%d\n", z[1]); delete[] y;
  int *a = new (int){3}; printf("%d\n", *a); delete a;
  int (*b)[3] = new (int[2][3]); b[1][2] = 8; printf("%d\n", b[1][2]); delete[] b;
  int **c = new (int *[2]); c[0] = nullptr; delete[] c;
  int *d = new (buf) int; *d = 6; printf("%d\n", *d);
  int n = 2; int *e = new int[n]; delete[] e;
  return 0;
}
