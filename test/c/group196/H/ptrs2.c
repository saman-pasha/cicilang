/* the end of a list by a pointer that walks it, and a pointer given one struct after another */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N { own char *t; own struct N *n; };
struct S { own char *a; own char *c; int k; };
static own struct N *node(const char *t) { own struct N *x = calloc(1, sizeof *x); if (!x) abort(); x->t = strdup(t); return x; }
static void append(struct N *h, own struct N *x) { struct N *q = h; while (q->n) q = q->n; q->n = move(x); }
static void drop(own struct N *h) { while (h) { own struct N *x = move(h->n); free(h->t); free(h); h = move(x); } }
int main(void) {
    own struct N *h = node("a"); append(h, node("b")); struct N *q = h; while (q->n) q = q->n; q->n = node("c"); for (q = h; q; q = q->n) puts(q->t); drop(move(h));
    struct S s = {0}, t = {0}; struct S *p = &s; p->a = strdup("s"); p = &t; p->a = strdup("t"); p->c = strdup("c"); p = &s; puts(p->a); free(s.a); s.a = NULL; p->a = strdup("s2"); puts(s.a); p = &t; free(t.c); p->c = strdup("c2"); puts(t.c); free(s.a); free(t.a); free(t.c); return 0;
}
