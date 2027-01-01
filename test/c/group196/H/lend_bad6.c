#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct rec { own char *name; int score; };
struct recs { own struct rec *v; int n; };
static void f(struct recs *a) { int k = (free(a->v[0].name), 1); a->v[0].name = NULL; (void)k; }
int main(void) { struct recs a = {calloc(1, sizeof(struct rec)), 1}; if (!a.v) return 1; a.v[0].name = strdup("n"); char *b = a.v[0].name; f(&a); puts(b); free(a.v[0].name); free(a.v); return 0; }
