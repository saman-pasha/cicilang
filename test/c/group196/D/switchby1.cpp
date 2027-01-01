int f() {
  int x = 1;
  switch (x) {
  case 1:
    int y = 2;
    return y;
  case 2:
    return 3;
  }
  return 0;
}
int g(int k) {
  int x = 1, z = 2;
  switch (k) {
  case 1:
    int y = 2;
    int w = 3;
    return y + w;
  default:
    return 3;
  }
  return x + z;
}
int h(int k) {
  int x = 1;
  if (k) goto l;
  int q = 1;
 l:
  return x;
}
int m(int k) { int a = 1; { int b = 2; switch (k) { case 1: { int c = 3; case 2: return a + b + c; } int d = 4; case 3: return d; } } int e = 5; switch (k) { case 1: return e; } return 0; }
