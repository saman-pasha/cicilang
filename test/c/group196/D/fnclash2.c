int f(int x) { return x; }
int f(double x);
int f(double x) { return 1; }
int k(void) { return f(); }
void v(int x);
int v(int x) { return x; }
int kk(void) { return v(1); }
int f2(int x) { return x; }
int f2(int x) { return x; }
int r(int x) { return x; }
char *r(int x) { return 0; }
int u(void) { int y = r(1); char *z = r(3); return y + r(2); }
