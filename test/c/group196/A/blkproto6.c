// (1.6.218) ... of an old-style definition
int k();
int k(a) int a; { return a; }
int m(void) { int k(); return k(3); }
int m2(void) { extern int k(); return k(3); }
int m3(void) { return k(3); }
