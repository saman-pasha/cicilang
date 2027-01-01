int f(void); void v(void); extern int volatile vo;
int g(int a, int b, int *p) {
  a, f(), b;
  f(), a, b;
  f(), f(), b;
  a, b, f();
  (a, b), f();
  a, (b, f());
  a, (a == b, b);
  a == b, f(), b;
  (void)a, b, a;
  a = 1, (a, 0), b;
  a = 1, b = 2, a == b;
  a, 0, b;
  int r = (a, b, a == b, 3);
  for (a = 0, b = 1; a < b, a < 3; a++, b++, f()) ;
  for (a, b; a, b, a < 3; a, b, a++) ;
  return a = 1, f(), a, b, r;
}
