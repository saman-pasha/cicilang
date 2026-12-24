struct S { int m; } s; int a[3]; int f(void);
void g(int);
int main(void) {
  typeof(s.m) x = 1;
  int *p = x;
  typeof(a[1] + 1) y = 1;
  int *q = y;
  __typeof__(f() + 1) z = 1;
  int *r = z;
  typeof(-a[0]) w = a[0];
  int *t = w;
  typeof((short)1) v = 1;
  int *u = v;
  typeof(1 ? 1 : 2) c = 1;
  int *cc = c;
  typeof(sizeof(int)) sz = 1;
  int *sp = sz;
  typeof(&s) ps = 1;
  typeof(s) *pp = 2;
  p = x;
  typeof(g((a[0] + 1) * 2)) vo;
  typeof(g(a[0] ? 1 : 2)) v2;
  typeof(g(s.m++)) v3;
  return 0;
}
