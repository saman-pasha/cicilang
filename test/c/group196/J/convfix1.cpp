struct S { int a; }; struct D : S { }; struct K { int a; K(int); K(const K &); }; enum E { x }; typedef S TS;
void fp(S *); void fv(S); void fi(int); void fip(int *); int *gp(); void fcp(const S *); void fr(S &); void fk(K);
void f(S s, S *p, int i, int *q, K k, K *kp, TS t, TS *tp, const S cs, const S *cp) {
  p = s;
  s = p;
  S *p1 = s;
  S s1 = p;
  S s2(p);
  i = q;
  q = i;
  int j = q;
  int *q1 = i;
  q = &q;
  int **qq = q;
  qq = q;
  fp(s); fv(p); fi(q); fip(i); fcp(s); fr(p); fk(kp);
  k = kp; kp = k;
  tp = t; t = tp;
  p = cs; s = cp;
  K k1 = kp; K k2(kp);
  E e = i; e = 1;
  double d = q; d = q; float fl = p;
}
S *r1(S s) { return s; }
S r2(S *s) { return s; }
int r3(int *s) { return s; }
int *r4(int s) { return s; }
int *r5(int **s) { return s; }
int **r6(int *s) { return s; }
int *r7() { return gp; }
int r8() { return r7; }
int r9(int *s) { int v = s + 1; int w = &v; bool b = s; return r8; }
struct M { int a; M &operator=(int *); M &operator=(double); }; struct U { int a; ~U(); };
void g(M m, M *pm, S *p, U u, U *pu, int *q, S arr[2], S &r, S *(*fp)()) {
  m = pm; m = p; m = "a"; u = pu; u = 1;
  p = arr[0]; p = r; r = p; r = 1; r = *q; p = *fp(); p = fp; q = arr; *p = &r;
  S *z = { r }; S w = { p }; S &rr = p; S &r2 = *q;
}
