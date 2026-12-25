/* a `.' over a pointer is read as the `->' that clang suggests: each one's word, and the expression's own after it; a comma's word goes with a refused right operand */
struct S { int a; struct S *n; int b[2]; };
int f(struct S *s, struct S t, int p) {
  s.a;
  s.a = 1;
  s.n->a = nosuch;
  s.n.a = 2;
  int x = s.a + s.zz;
  if (s.a) return s.b[0];
  s.b = 1;
  t->n->a = 1;
  (p, nosuch);
  p = _Generic(nosuch2, int: 1);
  return s.n.n.a + x;
}
