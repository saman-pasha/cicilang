/* a table that grows, its element dead */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
struct tab { own struct sub *v; int n; };
static int add(struct tab *t, const char *u) { own struct sub *p = realloc(t->v, (t->n + 1) * sizeof *p); if (!p) return -1; t->v = move(p); t->v[t->n].ud = u; t->v[t->n].n = 0; t->n++; return 0; }
int main(void) { struct tab t = {0}; { char w[4] = "abc"; add(&t, w); add(&t, "lit"); } for (int i = 0; i < t.n; i++) puts(t.v[i].ud); free(t.v); return 0; }
