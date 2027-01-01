int f(int x) { return x; }
int f(double x) { return x; }
int f(char *x) { return x[0]; }
int g(void) { return f(1); }
int h(void) { return f("a") + f(); }
