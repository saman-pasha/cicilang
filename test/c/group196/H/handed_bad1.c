/* an owner handed by its name after the free of its own field */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static int show(struct S *s) { return s->a ? s->a[0] : 0; }
static int peek(const struct S *s) { return s->a ? s->a[0] : 0; }
static void setk(struct S *s, int k) { s->k = k; }
int main(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; h->a = strdup("x"); free(h->a); int n = show(h); free(h); return n == 0; }
