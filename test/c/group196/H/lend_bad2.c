#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct rec { own char *name; int score; char *note; };
struct recs { own struct rec *v; int n; };
static struct rec *at(struct recs *a, int i) tie a { return a->v + i; }
static struct rec *at2(struct recs *a, int i) tie a { return at(a, i); }
static void f(struct recs *a) { struct rec *r = at2(a, 0); free(r->name); r->name = NULL; }
int main(void) { struct recs a = {calloc(1, sizeof(struct rec)), 1}; if (!a.v) return 1; a.v[0].name = strdup("n"); char *b = a.v[0].name; f(&a); puts(b); free(a.v[0].name); free(a.v); return 0; }
