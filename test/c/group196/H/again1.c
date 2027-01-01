// a function that calls itself over the object that it is handed, or over a part of it, and what the caller keeps
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct t { own struct t *l, *r; own char *s; int k; }; struct cell { own char *text; int k, to; }; struct sheet { own struct cell *v; int n; };
static int size(struct t *n) { return n ? 1 + size(n->l) + size(n->r) : 0; }
static void show(struct t *n, int d) { if (!n) return; show(n->l, d + 1); printf("%*s%s ", d, "", n->s ? n->s : "-"); show(n->r, d + 1); }
static void add(struct t *n, int d) { if (!n) return; n->k += d; add(n->l, d); add(n->r, d); }
static struct cell *at(struct sheet *s, int i) tie s { return i >= 0 && i < s->n ? &s->v[i] : NULL; }
static int value(struct sheet *s, int i, int d) { const struct cell *c = at(s, i); if (!c || d > 8) return 0; int v = value(s, c->to, d + 1); return c->k + v + (c->text ? (int)strlen(c->text) : 0); }
int main(void) {
  own struct t *t = calloc(1, sizeof *t); if (!t) return 1; t->s = strdup("root"); t->l = calloc(1, sizeof *t); if (t->l) t->l->k = 4;
  const char *name = t->s; const struct t *left = t->l; int n = size(t); add(t, 2); show(t, 0); if (name && left) printf("%s %d %d\n", name, n, left->k); free(t->l); free(t->s); free(t);
  struct sheet s = {calloc(3, sizeof(struct cell)), 3}; if (!s.v) return 1; s.v[0].k = 5; s.v[0].to = 2; s.v[2].to = -1; s.v[2].k = 1; const struct cell *c = &s.v[2]; printf("%d %d\n", value(&s, 0, 0), c->k); free(s.v); return 0;
}
