/* a null given to two owners in one expression */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a, *b; }; struct R { own char *a; own char *b; };
int main(void) { struct R r = { strdup("a"), strdup("b") }; free(r.a); free(r.b); r.a = r.b = NULL; own char *p, *q; p = q = NULL; p = strdup("p"); puts(p); free(p); own struct R *h = calloc(1, sizeof *h); if (!h) return 1; h->a = h->b = NULL; h->a = strdup("h"); puts(h->a); free(h->a); free(h); return q != NULL; }
