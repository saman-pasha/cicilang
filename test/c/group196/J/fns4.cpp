int f(int);
int g() {
  int a = b;
  f(1, 2);
  return e;
}
struct S { int m; };
int h(S s) {
  return s.n;
}
