// (1.6.218) an old-style definition's word before the one of its declaration
int f();
int g(void) { return 1/0; }
int f(int a) { return a; }
int h();
int g2(void) { return 1/0; }
int h(a) int a; { return a / 0; }
int i();
int g3(void) { return 1/0; }
int i(int);
