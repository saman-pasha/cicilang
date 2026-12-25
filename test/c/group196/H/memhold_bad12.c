/* ... which the caller stores where it outlives the local */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static void add(struct bus *b) { char w[4] = "abc"; sfree(move(b->subs)); b->subs = mk(w); }
int main(void) { struct bus b = {0}; add(&b); show(b.subs); sfree(move(b.subs)); return 0; }
