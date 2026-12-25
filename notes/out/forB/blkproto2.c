// (1.6.218) ... its words after a prototype of the file
int m(int a) { return a; }
int m2(int a) { return a; }
int m3(int);
int k1(void) { int m(); return m(1); }
int k2(void) { extern int m2(); return m2(1); }
int k3(void) { int m3(); return m3(1); }
int k4(void) { int m3(void); return m3(); }
