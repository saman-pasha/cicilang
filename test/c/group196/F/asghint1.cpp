struct S { int a; }; struct C { C(); int k; };
int g(); int *gp();
void t(long n, long *r, int *p, int **pp, S s, S *sp, C c, C *cp, const int *cip, int k, void (*fp)(), char ch) {
    n = r;
    r = n;
    p = k;
    k = p;
    pp = p;
    p = pp;
    k = *pp;
    p = *p;
    p = g();
    k = gp();
    s = sp;
    sp = s;
    sp = c;
    ch = p;
    n = p;
    k = cip;
    cip = k;
}
void t2(long n, long *r, int *p, int **pp, S s, S *sp, C c, C *cp, const int *cip, int k, void (*fp)(), char ch) {
    c = cp;
    cp = c;
    k = &k;
    p = &p;
    int *q = k;
    int j = p;
    int **qq = p;
    int *q3 = pp;
    S s2 = sp;
    S *s3 = s;
    fp = k;
    k = fp;
    k = g;
    k = &g;
    ch = "x";
}
