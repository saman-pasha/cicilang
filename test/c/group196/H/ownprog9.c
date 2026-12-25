/* an undo stack of tagged records */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
enum k { INS, DEL }; struct act { enum k k; int at; own char *text; };
struct doc { char buf[64]; own struct act *u; int n, cap; };
static int record(struct doc *d, enum k k, int at, const char *t) { if (d->n == d->cap) { int c = d->cap ? d->cap * 2 : 2; own struct act *u = realloc(d->u, (size_t)c * sizeof *u); if (!u) return 0; d->u = u; d->cap = c; } own char *s = strdup(t); if (!s) return 0; d->u[d->n++] = (struct act){ k, at, s }; return 1; }
static void ins(struct doc *d, int at, const char *t) { size_t k = strlen(t); memmove(d->buf + at + k, d->buf + at, strlen(d->buf + at) + 1); memcpy(d->buf + at, t, k); }
static void del(struct doc *d, int at, int k) { memmove(d->buf + at, d->buf + at + k, strlen(d->buf + at + k) + 1); }
static int undo(struct doc *d) { if (!d->n) return 0; struct act a = move(d->u[--d->n]); if (a.k == INS) del(d, a.at, (int)strlen(a.text)); else ins(d, a.at, a.text); free(a.text); return 1; }
int main(void) { struct doc d = { "hello", NULL, 0, 0 }; if (record(&d, INS, 5, " world")) ins(&d, 5, " world"); puts(d.buf); if (record(&d, DEL, 0, "hello")) del(&d, 0, 5); puts(d.buf); if (record(&d, INS, 0, "x")) ins(&d, 0, "x"); while (undo(&d)) puts(d.buf); free(d.u); return 0; }
