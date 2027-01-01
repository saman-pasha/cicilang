/* what new memory that a function returns holds: a parameter stored in a member of it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N { struct N *next; int v; };
static struct N *push(struct N *h, int v) { struct N *n = malloc(sizeof *n); if (!n) exit(1); n->next = h; n->v = v; return n; }
struct S { const char *name; int k; };
static struct S *mk(const char *n) { struct S *s = calloc(1, sizeof *s); if (!s) return NULL; s->name = n; return s; }
int main(int c, char **v) { struct N x = { 0, 5 }; struct N *h = push(&x, 1); printf("%d\n", h->next->v); free(h); struct S *s = mk("lit"), *t = mk(v[0]); if (s && t) puts(s->name); free(s); free(t); return 0; }
