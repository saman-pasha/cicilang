/* pointers that name one place for good, in the forms of C programs */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
struct holder { own char *name; struct buf v; struct buf w; };
static void set(struct buf *b, const char *s) { free(b->data); b->data = strdup(s); b->n++; }
static void both(struct holder *h) { struct buf *v = &h->v, *w = &h->w; set(v, "v"); set(w, "w"); char *p = v->data; set(w, "w2"); puts(p); if (w->data) puts(w->data); }
static int early(int c) { struct buf b = {0}; struct buf *p = &b; p->data = strdup("x"); if (c) { free(p->data); return 1; } if (!p->data) return 2; puts(p->data); free(b.data); return 0; }
static int loops(void) { struct buf b = {0}; struct buf *const p = &b; for (int i = 0; i < 3; i++) { set(p, "loop"); p->n += i; } char *q = p->data; puts(q); free((*p).data); p[0].data = NULL; return b.n; }
static int again(void) { struct buf a = {0}, b = {0}; struct buf *p = &a; p->data = strdup("a"); p = &b; p->data = strdup("b"); puts(a.data ? a.data : "-"); set(&a, "a2"); set(&b, "b2"); printf("%s %s\n", a.data, b.data); free(a.data); free(b.data); return 0; }
int main(void) { struct holder h = {0}; h.name = strdup("nm"); both(&h); struct buf *pv = &h.v; char *nm = h.name; set(pv, "z"); puts(nm); free(h.name); free(h.v.data); free(h.w.data); printf("%d%d\n", early(0), early(1)); printf("%d\n", loops()); return again(); }
