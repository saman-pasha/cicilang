/* a pointer whose one value is another's names the same struct */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
struct D { struct S base; own char *x; };
static void repl(struct S *s) { free(s->a); s->a = strdup("r"); }
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (!h) abort(); h->a = strdup("mk"); return h; }
static void del(own struct S *h) { free(h->a); free(h->c); free(h); }
static void own_(void) { own struct S *h = mk(); struct S *q = h; free(q->a); q->a = strdup("q"); char *b = h->a; q->k = 2; puts(b); repl(q); puts(h->a); free((*q).a); q[0].a = NULL; free(h->c); free(h); }
static void late(int c) { own struct S *h = mk(); struct S *q = NULL; if (c) q = h; if (q) { free(q->a); q->a = NULL; } if (!q) puts(h->a); del(move(h)); }
static void given(void) { own struct S *h = mk(); own struct S *q = move(h); puts(q->a); free(q->a); free(q->c); free(q); }
static void par(struct S *s) { struct S *q = s; free(q->a); q->a = strdup("par"); char *b = s->a; puts(b); }
static void inner(struct S *s) { struct S *q = s; { struct S s = {0}; s.a = strdup("in"); puts(q->a ? q->a : "-"); puts(s.a); free(s.a); } }
static void hide(struct S *s) { struct S *q = s; { own struct S *s = mk(); free(s->a); puts(q->a ? q->a : "-"); free(s->c); free(s); } }
struct T { own char *x; own char *a; };
static void twist(struct T *d) { struct S *q = (struct S *)d; char *b = q->a; free(d->a); d->a = NULL; puts(b); }
static int sh(struct S *q, struct S *s) { free(q->a); int n = s->a ? s->a[0] : 0; q->a = strdup("sh"); { struct S *q = s; repl(q); } return n; }
static void on(struct S *s, struct S *t) { struct S *q = s; s = t; char *p = t->a; repl(q); puts(p ? p : "-"); puts(s->a ? s->a : "-"); }
static void der(struct D *d) { struct S *q = (struct S *)d; puts(q->a ? q->a : "none"); struct S *b = &d->base; repl(b); puts(d->base.a); }
static void each(void) { for (int i = 0; i < 2; i++) { own struct S *h = mk(); struct S *q; q = h; q->a[0] = (char)('0' + i); puts(q->a); del(move(h)); } }
int main(void) {
    own_(); late(0); late(1); given(); each(); struct S s = {0}, t = {0}; t.a = strdup("t"); par(&s); inner(&s); hide(&s); struct T w = { strdup("tx"), strdup("ta") }; twist(&w); free(w.x); free(w.a); printf("%d\n", sh(&s, &t)); on(&s, &t); struct D d = {0}; der(&d);
    free(s.a); free(s.c); free(t.a); free(t.c); free(d.base.a); free(d.base.c); free(d.x); return 0;
}
