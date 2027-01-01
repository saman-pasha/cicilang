struct S { int a : 3; int b; } s;
int *p = &s.a;
int q = sizeof(s.a);
int f(struct S *p) {
  int *r = &p->a;
  return sizeof p->a + sizeof(p->b) + *&s.a;
}
