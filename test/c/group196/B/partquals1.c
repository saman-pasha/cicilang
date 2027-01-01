struct L { struct L *next; char *key; int a[3]; int x; const int cx; struct { int y; } in; volatile int v; };
void f1(const struct L *p, const struct L cs) {
  int *a = &p->x;
  struct L **b = &p->next;
  int *c = p->a;
  int *d = &p->a[1];
  int *e = &p->in.y;
  int *h = &cs.x;
  int (*n)[3] = &p->a;
  int *z = &(*p).x;
  int *y = &p[1].x;
  int *w = cs.a + 1;
  b = &p->next;
  int *k = &cs.v;
}
struct M { struct L l; int m[2][3]; };
extern const struct M gm; const int ca[2][3]; extern const struct L arr[4];
int *g(const struct M *q, volatile struct M *r) {
  int *a = &q->l.x, *b = q->l.a, *c = q->m[1], (*d)[3] = q->m, *e = &gm.m[1][2], *f = ca[1], *h = &arr[2].x, *i = &r->l.x;
  int *j = arr->a; int *j2 = &arr->x; f1(&q->l, q->l); const int *ok = &q->l.x; void *vp = &q->l.x; vp = q; char *cp = q->l.key;
  return &q->l.x;
}
