/* ... through a second pointer that copies the first */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void cleara(struct S *s) { free(s->a); s->a = NULL; }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
static void del(own struct S *h) { if (!h) return; free(h->a); free(h->c); free(h); }
int main(int c, char **v) { (void)v; struct S s = {0}, t = {0}, u = {0}; struct S *q = c > 1 ? &t : &s; struct S *r = c > 7 ? &u : q; r->a = strdup("x"); free(t.a); free(u.a); return s.k; }
