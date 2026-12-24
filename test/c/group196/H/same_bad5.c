/* a pointer declared before the owner's block, read in the next pass */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void cleara(struct S *s) { free(s->a); s->a = NULL; }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
static void del(own struct S *h) { if (!h) return; free(h->a); free(h->c); free(h); }
int main(void) { struct S *q = NULL; for (int i = 0; i < 2; i++) { if (q) puts(q->a); own struct S *h = mk(); if (!h) return 1; q = h; del(move(h)); } return 0; }
