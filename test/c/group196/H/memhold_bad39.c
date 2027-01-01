/* a function's store into a block of the caller's object */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static void set(struct sub *s, const char *u) { s->ud = u; }
static void on(struct bus *b) { char w[4] = "abc"; if (b->subs) set(b->subs, w); }
int main(void) { struct bus b = {0}; b.subs = calloc(1, sizeof *b.subs); on(&b); if (b.subs) puts(b.subs->ud); sfree(move(b.subs)); return 0; }
