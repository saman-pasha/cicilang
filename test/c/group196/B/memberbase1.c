enum { TA, TB }; struct S { int l; }; int gf(void); struct S sf(void);
int b3(void) { return "ab".x; }
int b4(void) { return (1 + 2)->y; }
int b5(void) { return 3 .x; }
int b6(void) { return gf().x; }
int b7(int a[3]) { int b[2]; return a.x + b.x; }
int b8(void) { return gf.x + gf->x; }
int b9(void) { return sf().x + sf()->l; }
int e1(int l) { return &l(); }
int e2(int *l) { return *&l() + &l[0](); }
int c3(void) { TA.len = 3; TA = 3; TA++; &TA; gf() = 2; return 0; }
int c4(double d) { return d.x + (d + 1).x + (d ? 1 : 2).x; }
