/* a conditional's precedence in a block's initializer list, at its own line (1.6.196) */
int f(int x, _Bool b, _Bool c) {
  int a[] = { 1,
    x + b ? 2 : 3,
    x - c ? 4 : 5 };
  struct { int k, m; } s = { x,
    x + (b && c) ? 6 : 7 };
  static int t[2] = { 1,
    2 + (1 == 1) ? 3 : 4 };
  return a[1] + s.m + t[1];
}
int main(void) { return 0; }
