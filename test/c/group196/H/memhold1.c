/* what new memory holds: a borrow in a member goes where the memory goes, and the memory may go back after the borrow ended */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static int on(struct bus *b, const char *u) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->ud = u; s->next = move(b->subs); b->subs = move(s); return 0; }
static void lnk(struct bus *b, own struct sub *s) { if (!s) return; sfree(move(s->next)); s->next = move(b->subs); b->subs = move(s); }
static void set(struct sub *s, const char *u) { s->ud = u; }
static void clear(struct bus *b) { sfree(move(b->subs)); b->subs = NULL; }
static void bus_free(struct bus *b) { while (b->subs) { own struct sub *s = move(b->subs); b->subs = move(s->next); free(s); } }
static void eat(own struct sub *s) { if (!s) return; char w[4] = "own"; sfree(move(s->next)); s->next = mk(w); show(s); sfree(move(s)); }
static void val(struct bus b) { char w[4] = "val"; sfree(move(b.subs)); b.subs = mk(w); show(b.subs); sfree(move(b.subs)); }
struct dir { own struct sub *subs; const struct sub *cur; };
static int add(struct dir *d, const char *u) { own struct sub *s = mk(u); if (!s) return -1; s->next = move(d->subs); d->subs = move(s); return 0; }
static void two(struct bus *a, struct bus *b, const char *u, const char *v) { on(a, u); on(b, v); }
static void later(struct bus *b, const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return; char w[4] = "abc"; s->ud = w; printf("%s ", s->ud); s->ud = u; clear(b); b->subs = move(s); }
int main(void) {
  struct bus b = {0}, c = {0};
  { char w[4] = "abc"; on(&b, w); on(&b, "lit"); show(b.subs); for (struct sub *s = b.subs; s; s = s->next) puts(s->ud); }
  int n = 0; for (struct sub *s = b.subs; s; s = s->next) n++;   /* `ud' is dead, `next' is not */
  printf("%d\n", n);
  while (b.subs) { own struct sub *s = move(b.subs); b.subs = move(s->next); free(s); }
  on(&b, "k"); { char w[4] = "abc"; if (b.subs) set(b.subs, w); show(b.subs); } clear(&b);
  own struct sub *s = NULL;
  { char w[4] = "def"; s = mk(w); show(s); }
  sfree(move(s));
  own char *p = strdup("ghi"); if (!p) return 1;
  own struct sub *t = calloc(1, sizeof *t); if (!t) { free(p); return 1; }
  t->ud = p; puts(t->ud);   /* a member of new memory holds an owner's borrow */
  const char *q = p; t->ud = q; lnk(&c, move(t)); show(c.subs);
  clear(&c); free(p);
  { char w[4] = "jkl"; on(&c, w); } clear(&c);   /* what a list held is gone with it */
  { char w[4] = "mno"; on(&c, w); show(c.subs); clear(&c); }
  char w[4] = "pqr", x[4] = "stu"; two(&b, &c, w, x); show(b.subs); show(c.subs); clear(&c);
  own struct sub *k = mk("vwx"); if (!k) { clear(&b); return 1; }
  set(k, w); show(k); lnk(&b, move(k)); show(b.subs); later(&b, "yz"); show(b.subs); clear(&b);
  { char v[4] = "123"; on(&b, v); show(b.subs); } bus_free(&b);
  own struct sub *e = mk("456"); eat(move(e));
  struct bus y = {0}; on(&y, "789"); val(y);
  own struct sub *z = mk("0"); struct dir d = {0}; { char v[4] = "abc"; add(&d, v); show(d.subs); } d.cur = z; show(d.cur); sfree(move(d.subs));
  if (z) { { char v[4] = "def"; z->ud = v; show(z); } z->ud = "g"; show(z); } if (z) { { char v[4] = "hij"; z->ud = v; } set(z, "k"); } sfree(move(z));
  return 0;
}
