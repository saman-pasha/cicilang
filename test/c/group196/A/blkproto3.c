// (1.6.218) ... and before one
int k1(void) { int m(); return m(1); }
int m(int a) { return a; }
int k2(void) { int n(); return n(1); }
int k3(void) { int n(int); return n(1); }
int k5(void) { int n(); return n(1); }
