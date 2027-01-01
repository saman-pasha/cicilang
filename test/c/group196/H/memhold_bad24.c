/* of two borrows that a block took from the list and its own, the one that ends first */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static int on(struct bus *b, const char *u) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->ud = u; s->next = move(b->subs); b->subs = move(s); return 0; }
static void set(struct sub *s, const char *u) { s->ud = u; }
int main(void) { struct bus b = {0}; char x[4] = "out"; on(&b, x); own struct sub *t = NULL; { char w[4] = "in"; if (b.subs) set(b.subs, w); t = move(b.subs); b.subs = NULL; show(t); } show(t); sfree(move(t)); return 0; }
