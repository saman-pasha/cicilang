#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct t { own struct t *l; own char *s; int k; };
static void wipe(struct t *n) { struct t *q = n; if (!q) return; free(q->s); q->s = NULL; wipe(q->l); }
static const char *under(struct t *n) tie n->l { return n->l ? n->l->s : NULL; }
int main(void) { struct t t = {NULL, NULL, 1}; t.l = calloc(1, sizeof t); if (!t.l) return 1; t.l->s = strdup("a"); const char *b = under(&t); wipe(&t); if (b) puts(b); free(t.l); return 0; }
