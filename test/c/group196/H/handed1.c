/* a function that does not read the field takes the struct while it is gone */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static int show(struct S *s) { return s->a ? s->a[0] : 0; }
static int peek(const struct S *s) { return s->a ? s->a[0] : 0; }
static void setk(struct S *s, int k) { s->k = k; }
static int next(struct S *s) { free(s->a); setk(s, s->k + 1); s->a = strdup("y"); return show(s); }
int main(void) { struct S s = {0}; s.a = strdup("x"); int n = next(&s) + peek(&s); free(s.a); setk(&s, 5); s.a = NULL; own struct S *h = malloc(sizeof *h); if (!h) return 1; setk(h, 4); h->a = strdup("z"); n += show(h); free(h->a); setk(h, 6); n += h->k; free(h); printf("%d %d\n", n, s.k); return 0; }
