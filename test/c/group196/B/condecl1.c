int c(void);
int f(void) { while (int x = c()) { return x; } return 0; }
int g(void) { if (int x = c()) return x; return 0; }
int h(void) { switch (int x = c()) { default: return x; } }
int k(void) { do { } while (int x = c()); return 0; }
int s1(void) { if (struct S { int a; } s = c()) return 1; if (const int y = 3) return 2; while (unsigned z = 1) ; return h; }
