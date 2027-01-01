#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct t { own struct t *l; own char *s; int k; };
static void cut(struct t *n) { free(n->s); n->s = NULL; } static void run(struct t *n, void (*run)(struct t *)) { run(n); }
int main(void) { struct t t = {NULL, NULL, 1}; t.s = strdup("a"); const char *b = t.s; run(&t, cut); if (b) puts(b); free(t.s); return 0; }
