#include <stdlib.h>
#include <string.h>
struct cell { own char *t; int w; }; struct row { own struct cell *c; int n; }; struct table { own struct row *r; int n; };
static int add(struct table *t, int i, const char *s) { struct row *r = &t->r[i]; own struct cell *c = realloc(r->c, (r->n + 1) * sizeof *c); if (!c) return -1; free(c); r->c = NULL; r->n = 0; return 0; }
int main(void) { struct table t = {calloc(1, sizeof(struct row)), 1}; if (!t.r) return 1; t.r[0].c = calloc(1, sizeof(struct cell)); if (!t.r[0].c) { free(t.r); return 1; } t.r[0].n = 1; t.r[0].c->t = strdup("a"); add(&t, 0, "b"); for (int j = 0; j < t.r[0].n; j++) free(t.r[0].c[j].t); free(t.r[0].c); free(t.r); return 0; }
