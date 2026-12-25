#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; const char *s; own char *o; };
static struct it *mk(struct it *q) { struct it *p = calloc(1, sizeof *p); if (!p) return NULL; p->s = q->s; *p = (struct it){p->k + 1, p->s, NULL}; return p; }
int main(void) { own char *b = strdup("b"); struct it a = {1, NULL, NULL}; a.s = b; struct it *r = mk(&a); free(b); if (r) puts(r->s); free(r); return 0; }
