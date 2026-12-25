#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct t { own struct t *l; own char *s; int k; };
static void both(struct t *a, struct t *b, int d) { free(a->s); a->s = NULL; if (d) both(b, a, 0); }
int main(void) { struct t x = {NULL, NULL, 0}, y = {NULL, NULL, 0}; y.s = strdup("a"); const char *b = y.s; both(&x, &y, 1); if (b) puts(b); free(y.s); return 0; }
