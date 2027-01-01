/* what a field points to replaced through it: the borrow of a node's text ends, the field itself unwritten */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N { own char *t; };
struct S { own struct N *n; int k; };
static void re(struct N *n, const char *t) { free(n->t); n->t = strdup(t); }
static void name(struct S *s, const char *t) { re(s->n, t); }
int main(void) { struct S s = {0}; s.n = calloc(1, sizeof *s.n); if (!s.n) return 1; s.n->t = strdup("a"); char *p = s.n->t; name(&s, "b"); puts(p); free(s.n->t); free(s.n); return s.k; }
