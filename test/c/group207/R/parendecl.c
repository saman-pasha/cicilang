typedef int T;
struct S { int (*const pf)(void); int *const q; };
int f(void) { return 0; }
int (*const gg)(void) = f;
void g(struct S *s, int (*const h)(int), T const u) {
  static T (*const pt[2])(void) = { f };
  T (*pg)(void) = f;
  double pg;
  s->pf = 0;
  s->q = 0;
  h = 0;
  u = 1;
  pt[0] = 0;
  gg = 0;
}
int k(void) { const int i = 0; i->m; return f(i); }
