typedef int (^B)(int);
int k;
int f(
  B b) { return b(1); }
int g(void) { return f(^(int x) { return x; }); }
