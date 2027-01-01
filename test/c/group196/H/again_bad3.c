#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct t { own struct t *l; own char *s; int k; };
static void wipe(struct t *n) { if (!n) return; if (n->k) { free(n->s); n->s = NULL; } wipe(n->l); }
int main(void) { struct t t = {NULL, NULL, 0}; t.l = calloc(1, sizeof t); if (!t.l) return 1; t.l->k = 1; t.l->s = strdup("a"); struct t *x = t.l; const char *b = x->s; wipe(&t); if (b) puts(b); free(t.l); return 0; }
