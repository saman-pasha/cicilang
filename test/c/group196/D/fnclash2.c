int f(int x) { return x; }
int f(double x);
int f(double x) { return 1; }
int k(void) { return f(); }
void v(int x);
int v(int x) { return x; }
int kk(void) { return v(1); }
int f2(int x) { return x; }
int f2(int x) { return x; }
