/* addresses compared and taken from one another in the initializers of static objects: constants (C17 6.6/9) */
int printf(const char *, ...);
int gi, gj, a[4];
struct S { int x, y; int m[3]; } s;
int f(void) { return 0; }
int g(void) { return 1; }
int n1 = &gi == 0, n2 = 0 != &gi, n3 = !(&s.y == 0), n4 = a == 0 ? 3 : 4, n5 = f != 0, n6 = &gi == 0 || 0;
long d1 = &a[3] - &a[1], d2 = (a + 3) - a, d3 = &s.m[2] - s.m;
int c1 = &a[3] > &a[1], c2 = &s.y != &s.x, c3 = &gi == &gj, c4 = f == g, c5 = &f == f, c6 = &a[2] == a + 2, c7 = &a[1] <= a, c8 = &gi != &gj;
static _Bool b1 = &gi != 0, b2 = f == 0;
int main(void) {
  static int l[3];
  static long d4 = &l[2] - l;
  static int c9 = &l[2] == l + 2, n7 = "x" != 0;
  printf("%d %d %d %d %d %d\n", n1, n2, n3, n4, n5, n6);
  printf("%ld %ld %ld %ld\n", d1, d2, d3, d4);
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", c1, c2, c3, c4, c5, c6, c7, c8, c9, n7, b1, b2);
  return 0;
}
