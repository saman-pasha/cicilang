/* ... of an owner on one road */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void cleara(struct S *s) { free(s->a); s->a = NULL; }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
static void del(own struct S *h) { if (!h) return; free(h->a); free(h->c); free(h); }
int main(int c, char **v) { (void)v; own struct S *h = mk(); if (!h) return 1; struct S *q = NULL; if (c < 2) q = h; free(h->a); h->a = NULL; if (q) q->a = strdup("x"); free(h->c); free(h); return 0; }
