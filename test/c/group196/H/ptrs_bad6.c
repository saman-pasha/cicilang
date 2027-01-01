/* the name of the struct declared again in a block where the store stands */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void cleara(struct S *s) { free(s->a); s->a = NULL; }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
static void del(own struct S *h) { if (!h) return; free(h->a); free(h->c); free(h); }
int main(int c, char **v) { (void)v; struct S s = {0}, t = {0}; struct S *q = c > 1 ? &t : &s; { struct S s = {0}; s.a = strdup("i"); q->a = strdup("x"); puts(s.a); free(s.a); } free(t.a); return s.k; }
