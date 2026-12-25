#include <string.h>
struct L { struct L *next; char *key; int a[3]; int x; const char *n; }; typedef const struct L CL; typedef struct L LT;
int take(int *p); void *tv(void *p); struct W { CL c; LT l; const LT cl; int *ip; };
int *f(const struct L *p, CL *q, const LT cs, struct W *w, const struct W *cw, int c) {
  char *k = p->key; int *i1 = p->key; char *const *kp = &p->key; const char *n = p->n; const char **np = &p->n;
  take(p->a); take(&q->x); take(cs.a + 1); take(&w->c.x); take(&w->l.x); take(&w->cl.a[2]); take(cw->ip); take(&cw->l.x); take(c ? p->a : 0); take((c, p->a)); take(*&p->a);
  tv(&p->x); tv(p->a); memcpy(p->a, cs.a, 4); memset(&cs.x, 0, 4); strcpy(p->key, p->n); if (&p->x == &w->l.x) return 0; if (&p->x == (int *)&q->x) return 1 + (int *)&p->x;
  __auto_type z = p->x; z = 3; __typeof__(p->x) y = 4; (void)y; struct L *l = p; l = p->next; l = &w->c; l = p->next->next; int *m = p->next->a; l = &cs; LT v = *p; v = cs; v.x = p->x; int *o = &v.x; int *s = cs.next->a;
  return p->a;
}
static const struct { int v[2]; struct L l; } tab[] = { { { 1 } } }; int *t1 = tab[0].v, *t2 = &tab[0].l.x, *t3 = &tab[1].v[1]; const int *t4 = tab[0].v; static const struct L gl; int **t5 = &gl.a, *t6 = gl.a + 1; struct { int *p; } t7 = { gl.a }, t8 = { &gl.x };
