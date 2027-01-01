/* the block that realloc could not grow is its owner's still, by the null test of an own result, and the fields of the new block are those of the old one */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct P { own struct S *in; }; struct Q { own struct S *in; int z; }; struct C { struct S *x, *y; struct S *tab; };
static void push_q1(struct T *t) { own struct S *w = realloc(t->v, 4 * sizeof *w); if (!w) return; t->v = w; }
static int q1(void) { struct T t = {0}; push_q1(&t); free(t.v); return 0; }
static void push_q3(struct T *t) { if (t->n == t->cap) { own struct S *w = realloc(t->v, 4 * sizeof *w); if (!w) return; t->v = w; t->cap = 4; } t->n++; }
static int q3(void) { struct T t = {0}; push_q3(&t); free(t.v); return 0; }
static int r3(void) { own int *p = malloc(8); if (!p) return 1; p[0] = 3; own int *q = realloc(p, 32); if (!q) { free(p); return 1; } q[1] = 4; printf("%d\n", q[0] + q[1]); free(q); return 0; }
static int r5(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; h->a = strdup("h"); own struct S *g = realloc(h, 2 * sizeof *g); if (!g) { free(h->a); free(h); return 1; } puts(g->a); free(g->a); free(g); return 0; }
static int roads(int c) { own char *a = malloc(4); own char *b = malloc(4); if (!a || !b) { free(a); free(b); return 1; } own char *q; if (c) { q = realloc(a, 8); if (!q) { free(a); free(b); return 1; } free(b); } else { q = realloc(b, 8); if (!q) { free(a); free(b); return 1; } free(a); } strcpy(q, c ? "a" : "b"); puts(q); free(q); return 0; }
int main(void) { return roads(0) | roads(1) | q1() | q3() | r3() | r5(); }
