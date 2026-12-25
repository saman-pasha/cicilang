int f7(int a) { goto l; l: return 0; }
int f8(int a) { l: ; l: ; return 0; }
int f9(int a) {
  l: a++;
  { m: a--; }
  if (a) { l: a++; }
  m: return a;
}
int g1(int a) { l: return a; }
struct S { struct N *n; struct M { int a; } m; };
int g2(struct S *s) { return s->n->q; }
int g3(void (*cb)(struct Z *z), struct Z *y) { return y->a; }
int g4(void) { struct K *k; { struct K; struct K *j = 0; return j->a; } }
int g5(void) { struct V { struct V2 *p; } v; return v.p->a; }
typedef struct W *Wp; int g6(Wp w) { return w->a; }
enum E1; int g7(enum E1 e) { return e; } int g8(void) { return sizeof(union X) + sizeof(enum E2); }
