struct S { int a : 3; int b; } s;
int f(struct S *p) {
  __typeof__(s.a) x = 1;
  int y = _Generic(s.a, int: 1, default: 2);
  return x + y + sizeof s.a + sizeof(int[sizeof(p->b)]) + sizeof(p->a + 0) + __alignof__(p->a);
}
int k[sizeof(s.a)];
enum { E = sizeof s.a };
