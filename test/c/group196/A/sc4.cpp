int x;
int f(void) {
  x @ 2;
  x = 3 @ 2;
  x = @ 2;
  return x @;
}
int g(int a) {
  if (a @) x = 1;
  if (a) @ x = 2;
  while (@ a) x = 3;
  f(@);
  f(a @ 2);
  x = u1;
  return u2;
}
int a[3 @];
int b[] = { 1, @ 2 };
struct s { int m @; int n; };
int h(void) { return u3; }
@
int c = u4;
int i(void) { @ return u5; }
int j(void) { int k = 1, @; return u6; }
