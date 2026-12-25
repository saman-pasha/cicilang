union U { int a; float b; };
struct S { int a; };
union U w = 3;
struct S s = 4;
struct S t = w;
struct S u[2] = 5;
int f(void) {
  static struct S k = 6;
  struct S m = 7;
  static union U n = 1.5;
  struct S *p = 8;
  return 0;
}
