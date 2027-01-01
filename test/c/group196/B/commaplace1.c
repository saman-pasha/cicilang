/* a comma's word at its left operand's own line, its macros' notes, and the inner comma's first (1.6.196) */
int g(int x, int y, int *p) {
  int a[] = { x + 1 ? 2 : 3,
    y << 1 + 2,
    x == y == 3, (x, 4) };
  int b[3] = { 1,
    y << 40, x / 0 };
  struct { int k; signed char c; } s = { x,
    300 }, t = { .k = 2,
    .c = 1.5 };
  static int st[] = { 1,
    1 << 2 + 3 };
  signed char d[2] = { 400,
    500 };
  return a[0] + b[1] + s.k + t.k + st[0] + d[0] + *p;
}
#define ID(x) x
int h(int, int);
int g2(int x, int y) {
  int a[] = { x,
    (x, 4) };
  int b = (x,
    y);
  b += h(x,
    (y, 2)) + ID((x,
      3));
  if (b &&
      (x == 2, y))
    b = (x
      , (y, 3)) +
      (ID(y), 4);
  for (int i = 0; (i, i < 3);
       (x, i++)) ;
  return a[0] + b; }
#define TW(x) ID(x)
#define LST(...) (__VA_ARGS__)
#define PX (x, 5)
int g3(int x, int y, int *p) {
  int a = ID((x, 3));
  a += (ID(y), 4);
  a += ID((y + 1, 4));
  a += (ID(y) + 1, 4);
  a += (TW(y), 4);
  a += LST(x, 4);
  a += LST(x + 1, 4);
  a += PX;
  a += ID((*p, 4));
  a += ID((-x, 4));
  a += (ID(-x), 4);
  a += (ID(x == 1), 4);
  a += TW((x, 4));
  return a; }
int main(void) { return 0; }
