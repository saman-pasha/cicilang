/* literals whose items are own, tied, or read the record that they replace */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; const char *s; own char *o; }; struct buf { own char *d; char *e tie d; const char *t; };
static void both(struct it *p, const char *s, own char *o) { free(p->o); *p = (struct it){2, s, move(o)}; }
static void next(struct it *p) { *p = (struct it){p->k + 1, "next", NULL}; }
static void fill(struct buf *b, const char *t) { free(b->d); *b = (struct buf){NULL, NULL, t}; }
int main(void) {
  struct it x = {0}; both(&x, "lit", strdup("own")); printf("%d%s%s\n", x.k, x.s, x.o); free(x.o); x.o = NULL; next(&x); printf("%d%s\n", x.k, x.s);
  struct it a = {1, "a", NULL}, *p = &a; const char *s = a.s; *p = (struct it){p->k + 1, p->s, NULL}; printf("%d%s%s\n", a.k, a.s, s);
  struct buf b = {strdup("d"), NULL, NULL}; b.e = b.d; fill(&b, "t"); puts(b.t); return b.d != NULL;
}
