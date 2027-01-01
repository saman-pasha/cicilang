/* a function that gives a record its values, and fails before it does: each call hands one whose fields are null */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct mat { own double *a; own char *name; int n; }; struct node { int v; own struct node *next; };
static int mk(struct mat *m, int n) { own double *a = n > 0 ? calloc(n, sizeof *a) : NULL; if (!a) return 0; m->a = move(a); m->name = strdup("m"); m->n = n; return 1; }
static int open_(struct mat *m, int n) { if (n < 0) return 0; if (m->name) puts(m->name); m->a = calloc(n, sizeof *m->a); if (!m->a) return 0; m->name = strdup("o"); m->n = n; return 1; }
static own struct node *link(own struct node *l, own struct node *n) { if (n->next) puts("tail"); n->next = move(l); return move(n); }
int main(void) {
  struct mat m = {0}; if (!mk(&m, 3)) return 1; m.a[1] = 2; printf("%g %s\n", m.a[1], m.name); free(m.a); free(m.name);
  m = (struct mat){0}; if (!mk(&m, 0)) puts("none"); free(m.a); free(m.name);
  struct mat o = {0}; if (!open_(&o, -3)) { puts("none"); if (open_(&o, 2)) puts(o.name); } free(o.a); free(o.name);
  own struct node *l = NULL; for (int i = 0; i < 3; i++) { own struct node *n = calloc(1, sizeof *n); if (!n) break; n->v = i; l = link(move(l), move(n)); }
  while (l) { own struct node *n = move(l->next); printf("%d ", l->v); free(l); l = move(n); } puts(""); return 0;
}
