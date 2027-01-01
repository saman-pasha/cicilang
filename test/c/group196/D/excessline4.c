int f(void);
int a1(void) {
  int x = 1;
  int a[1] = { x,
    x + 1 },
      b[1] = { x,
    x + 2 };
  return a[0] + b[0];
}
int a2(void) {
  int x = 1;
  struct { int m; } s[2] = {
    { x, x },
    { x,
      x } };
  return s[0].m;
}
int main(void) { return a1() + a2(); }
