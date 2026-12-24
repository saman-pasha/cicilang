/* what a function leaves in the own fields of the struct that it is handed: null after a clear, untouched by a reader, new memory after a refill */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct in { own char *t; int n; };
struct S { own char *a; own char *c; struct in in; int k; };
static void cleara(struct S *s);
static void clear(struct S *s) { free(s->a); s->a = NULL; free(s->c); s->c = NULL; free(s->in.t); s->in.t = NULL; }
static void clearb(struct S *s) { if (s != NULL && s->c) { free(s->c); s->c = NULL; } cleara(s); if (s) { free((*s).in.t); (*s).in.t = NULL; s->k = 0; } }
static void cleara(struct S *s) { if (!s) return; if (s->a) { free(s->a); s->a = NULL; } }
static void fill(struct S *s, const char *t) { free(s->a); s->a = strdup(t); }
static int show(struct S *s) { return printf("%s %s %d\n", s->a ? s->a : "-", s->c ? s->c : "-", s->k); }
static void setk(struct S *s, int k) { if (k > 9) return; s->k = k; if (s->a) s->a[0] = (char)('a' + k); show(s); }
static void both(struct S *s, struct S *t) { fill(s, "one"); clear(t); }
static int len(struct S *s) { int n = 0; for (const char *p = s->a; p && *p; p++) n++; return n; }
static void first(void) { struct S s = {0}; s.a = strdup("x"); s.c = strdup("y"); show(&s); clear(&s); s.a = strdup("z"); show(&s); clearb(&s); }
static void second(void) { struct S s = {0}; s.a = strdup("abc"); char *p = s.a; setk(&s, 2); puts(p); show(&s); printf("%s %d\n", p, len(&s)); cleara(&s); fill(&s, "d"); cleara(&s); }
static void third(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return; h->c = strdup("c"); char *q = h->c; fill(h, "heap"); puts(q); fill(h, h->c); show(h); clear(h); free(h); }
static void fourth(void) { struct S s = {0}, t = {0}; t.c = strdup("t"); both(&s, &t); show(&s); show(&t); cleara(&s); }
static void fifth(int c) { struct S s = {0}, t = {0}; struct S *q = c ? &s : &t; show(q); setk(q, c); char *p = q->a; puts(p ? p : "none"); clear(q); }
int main(void) { first(); second(); third(); fourth(); fifth(0); fifth(1); return 0; }
