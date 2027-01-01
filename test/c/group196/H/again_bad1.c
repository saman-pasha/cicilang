#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct t { own struct t *l; own char *s; int k; };
static void wipe(struct t *n, int d) { if (!n || !d) return; free(n->s); n->s = NULL; wipe(n, d - 1); }
int main(void) { struct t t = {NULL, NULL, 1}; t.s = strdup("a"); const char *b = t.s; wipe(&t, 2); if (b) puts(b); free(t.s); return 0; }
