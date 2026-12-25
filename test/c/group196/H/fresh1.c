/* a plain pointer that holds a new struct with own fields: freed by its name, or handed on, given back and stored as before */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void setk(struct S *s) { s->k = 2; }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (!h) abort(); h->a = strdup("mk"); return h; }
static void del(own struct S *h) { free(h->a); free(h->c); free(h); }
static void here(void) { struct S *h = calloc(1, sizeof *h); if (!h) return; h->a = strdup("x"); repl(h); puts(h->a); free((*h).a); free(h->c); free(h); }
static void raw(void) { struct S *h = (struct S *)malloc(sizeof *h); if (h == NULL) return; setk(h); printf("%d\n", h->k); free(h); }
static struct S *made(int c) { struct S *h = calloc(1, sizeof *h); if (!h) return NULL; if (c) { free(h); return NULL; } h->a = strdup("made"); return h; }
static void either(int c) { struct S *h = mk(); if (c) { puts(h->a); del(h); return; } free(h->a); free(h->c); free(h); }
static void other(void) { struct S *h = calloc(1, sizeof *h); if (!h) return; struct S *g = h; g->k = 2; if (h->k > 5) { free(h); return; } printf("%d\n", g->k); free(g); }
static void row(void) { struct S *v = calloc(2, sizeof *v); if (!v) return; v[1].k = 4; printf("%d\n", v[1].k + v->k); free(v); }
static void by(void (*f)(struct S *)) { struct S *h = calloc(1, sizeof *h); if (!h) return; f(h); printf("%d\n", h->k); free(h); }
int main(void) { here(); raw(); struct S *m = made(0); if (m) { puts(m->a); free(m->a); free(m); } printf("%d\n", made(1) == NULL); either(0); either(1); other(); row(); by(setk); return 0; }
