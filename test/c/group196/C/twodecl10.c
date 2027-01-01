int f(void) { return 1; }
int f(void) __attribute__((deprecated));
int g(void) __attribute__((deprecated));
int g(void) { return 2; }
int v = 1;
extern int v __attribute__((deprecated));
int h(void) __attribute__((warn_unused_result));
int h(void) { return 1; }
int k(void) { return 1; }
int k(void) __attribute__((warn_unused_result, pure));
int u(void) { h(); k(); return f() + g() + v; }
int w;
extern int w __attribute__((deprecated));
int x(void) { return w; }
