struct S { int a; };
int f(struct S s) {
  int k = s;
  char c = 300;
  return c + k;
}
int g(int n) { n(3); char c = 301; return c; }
int h(int n) { *n = 1; char c = 302; return c; }
int i(const int n) { n = 1; char c = 303; return c; }
int j(int n) { goto L; char c = 304; return c; }
