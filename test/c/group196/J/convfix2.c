struct S { int a; }; typedef struct S TS;
void fp(struct S *); void fv(struct S); void fi(int); void fip(int *); int *gp(void); void fcp(const struct S *);
void f(struct S s, struct S *p, int i, int *q, TS t, TS *tp, const struct S cs, const struct S *cp) {
  p = s;
  s = p;
  struct S *p1 = s;
  struct S s1 = p;
  i = q;
  q = i;
  int j = q;
  int *q1 = i;
  q = &q;
  int **qq = q;
  qq = q;
  fp(s); fv(p); fi(q); fip(i); fcp(s);
  tp = t; t = tp;
  p = cs; s = cp;
  double d = q; d = q; float fl = p;
}
struct S *r1(struct S s) { return s; }
struct S r2(struct S *s) { return s; }
int r3(int *s) { return s; }
int *r4(int s) { return s; }
int *r5(int **s) { return s; }
int **r6(int *s) { return s; }
int *r7(void) { return gp; }
int r8(void) { return r7; }
int r9(int *s) { int v = s + 1; int w = &v; return r8; }
