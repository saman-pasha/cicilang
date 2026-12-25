/* new memory that one road gives to static storage */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static struct bus g;
static int reg(struct bus *b, const char *u, int k) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->ud = u; if (k) { s->next = move(g.subs); g.subs = move(s); return 0; } s->next = move(b->subs); b->subs = move(s); return 0; }
static void leave(struct bus *b) { char w[4] = "abc"; reg(b, w, 1); }
int main(void) { struct bus b = {0}; leave(&b); if (g.subs) puts(g.subs->ud); sfree(move(b.subs)); return 0; }
