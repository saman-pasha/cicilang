/* a pointer that names one of several structs with own fields: what it stores is freed by each struct's own name, or through it where it names one */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
struct V { own char *v[2]; own char *n; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static void cleara(struct S *s) { free(s->a); s->a = NULL; }
static void named(struct V *v, const char *t) { free(v->n); v->n = strdup(t); }
static void two(int c) { struct S s = {0}, t = {0}; struct S *q = c ? &s : &t; q->a = strdup("x"); puts(q->a); char *b = q->a; b[0] = 'y'; puts(b); free(s.a); free(t.a); }
static void road(int c) { struct S s = {0}, t = {0}; s.a = strdup("s"); struct S *q = NULL; if (c) q = &t; else q = &s; char *b = s.a; q->k = 3; puts(b); cleara(&t); repl(q); puts(q->a); cleara(&s); cleara(&t); }
static void clr(int c) { struct S s = {0}, t = {0}; struct S *q = c ? &s : &t; cleara(q); repl(&s); puts(s.a); free(s.a); }
static void hid(int c) { struct S s = {0}, t = {0}; struct S *q = c ? &t : &s; { struct S s = {0}; s.a = strdup("in"); puts(s.a); free(s.a); } q->a = strdup("out"); puts(q->a); free(s.a); free(t.a); }
static void arrs(int c) { own struct V *s = calloc(1, sizeof *s); own struct V *t = calloc(1, sizeof *t); if (!s || !t) abort(); struct V *q = c ? s : t; s->v[0] = strdup("e"); named(q, "n"); puts(q->n); puts(s->v[0]); free(s->v[0]); s->v[0] = NULL; free(s->n); free(t->n); free(s); free(t); }
static void loop(struct S *s, struct S *t) { for (int i = 0; i < 2; i++) { struct S *q = i ? s : t; free(s->c); s->c = strdup(i ? "one" : "nil"); puts(q->a ? q->a : "-"); } }
static void moved(struct S *p, struct S *n) { struct S *b = p; repl(b); p = n; repl(p); puts(b->a); puts(p->a); char *q = b->a; repl(p); puts(q); }
int main(void) {
    for (int c = 0; c < 2; c++) { two(c); road(c); clr(c); hid(c); arrs(c); }
    struct S s = {0}, t = {0}; s.a = strdup("ss"); loop(&s, &t); moved(&s, &t); free(s.a); free(s.c); free(t.a); free(t.c); return 0;
}
