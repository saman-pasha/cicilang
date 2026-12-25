/* the owner given another struct after the pointer took its value */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void cleara(struct S *s) { free(s->a); s->a = NULL; }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
static void del(own struct S *h) { if (!h) return; free(h->a); free(h->c); free(h); }
int main(void) { own struct S *h = mk(); if (!h) return 1; struct S *q = h; char *b = q->a; puts(b); del(move(h)); h = mk(); if (!h) return 1; puts(q->a); del(move(h)); return 0; }
