int f(void) { int k = 1; int a[3] = {1, 2, 3}; void (^b)(void) = ^{ k = 2; }; void (^c)(void) = ^{ k++; }; b(); c();
  int (^d)(void) = ^{ return a[1]; }; (void)d;
  int (^e)(int) = ^(char *p) { return p != 0; }; (void)e;
  return k; }
typedef int (^B)(void);
B g(int k) { return ^{ return k; }; }
B h(void) { return ^{ return 4; }; }
int m(B b) { b(1); return b; }
