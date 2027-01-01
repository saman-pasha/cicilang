static int rec(int a) { return a ? rec(a - 1) : 0; }
static int uneval(void) { return 1; }
static int proto(int);
static int decl2(void); static int decl2(void) { return 2; }
static inline int inl(void) { return 3; }
static int gv; static const int gc = 4; static int gset;
static int a1(void); static int b1(void) { return a1(); } static int a1(void) { return b1(); }
static int __attribute__((unused)) att(void) { return 1; }
int g(int x,
      int y,
      int z) {
  gset = 1; int sz = sizeof(uneval());
  int n = 3; { int n = 4; n++; }
  int s = 0; for (;;) { s += 1; if (x) break; }
  int c1, c2; c1 = 1, c2 = 2; (void)(c1 = 3);
  int m; if ((m = x)) return 1;
  register int r = 1; int *pp; pp = &n;
  switch (x) { case 1: { int q; break; } }
  struct T { int k; } t; t.k = 1; int ar[2]; ar[0] = 1;
  return sz; dead: goto dead;
}
int h(int k) { k = 2; int a = 1, b
  = 2; return ({ int zz = 1; 5; }); }
