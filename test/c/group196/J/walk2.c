struct S { int a; };
int f(struct S s) {
  int k = s.b;
  char c = 300;
  int n = 3.5;
  return n + c + k;
}
int g(int n) { char c = 300; return c; }
