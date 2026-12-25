/* functions that give the own fields of a struct their first values: called over a struct that holds none */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; const char *b; int k; };
static void init(struct S *s) { s->a = NULL; s->c = NULL; s->b = "b"; s->k = 1; }
static void with(struct S *s, const char *t) { init(s); s->c = strdup(t); if (s->c) s->k++; }
static void both(struct S *s, struct S *t) { s->a = strdup("s"); s->c = NULL; s->b = NULL; s->k = 0; init(t); t->k = 7; }
static void road(struct S *s, int c) { if (c) { init(s); return; } s->k = 9; s->b = NULL; s->a = strdup("road"); s->c = NULL; }
void zero(struct S *s) { memset(s, 0, sizeof *s); }
void reset(struct S *s) { *s = (struct S){ .k = 4 }; }
static void clear(struct S *s) { free(s->a); s->a = NULL; free(s->c); s->c = NULL; }
static void setk(struct S *s, int k) { s->k = k; }
static void show(struct S *s) { printf("%s %s %s %d\n", s->a ? s->a : "-", s->c ? s->c : "-", s->b ? s->b : "-", s->k); }
int main(void) {
    struct S s; init(&s); show(&s); s.a = strdup("x"); show(&s); clear(&s); with(&s, "w"); show(&s); clear(&s);
    struct S t; setk(&t, 3); printf("%d\n", t.k); both(&s, &t); show(&s); show(&t); clear(&s); road(&s, 0); show(&s); free(s.a); road(&s, 1); show(&s); clear(&s);
    struct S z; zero(&z); show(&z); z.a = strdup("z"); show(&z); free(z.a); reset(&z); show(&z);
    own struct S *h = malloc(sizeof *h); if (!h) abort(); init(h); show(h); struct S *q = h; q->a = strdup("heap"); show(q); clear(q); with(q, "again"); show(h); clear(h); free(h);
    struct S *p = malloc(sizeof *p); if (!p) abort(); with(p, "plain"); show(p); clear(p); free(p); return 0;
}
