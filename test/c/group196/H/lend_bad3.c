#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct rec { own char *name; int score; char *note; };
struct recs { own struct rec *v; int n; };
static struct rec *at(struct recs *a, int i) tie a { return a->v + i; }
static void g(struct rec *r) { free(r->name); r->name = NULL; }
static void f(struct recs *a) { g(at(a, 0)); }
int main(void) { struct recs a = {calloc(1, sizeof(struct rec)), 1}; if (!a.v) return 1; a.v[0].name = strdup("n"); char *b = a.v[0].name; f(&a); puts(b); free(a.v[0].name); free(a.v); return 0; }
