typedef void (^B)(void);
struct S { B const f; };
void g(B const q, const B r, struct S *s) {
  int z;
  q = 0;
  r = 0;
  s->f = 0;
  void (^const m[2])(void) = { 0 }; m[0] = 0;
  static void (^const n)(void) = 0; n = 0;
  *n;
  z = -n;
  n->x;
  switch (n) { }
}
const B gb = 0;
void h(void) { gb = 0; B c = gb; const B d = c; if (d) d(); }
