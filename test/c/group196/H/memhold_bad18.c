/* an owner whose borrow the memory takes along */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static void put(struct bus *b, const char *u) { own char *p = strdup(u); own struct sub *s = calloc(1, sizeof *s); if (!s || !p) { free(p); free(s); return; } s->ud = p; sfree(move(b->subs)); b->subs = move(s); free(p); }
int main(void) { struct bus b = {0}; put(&b, "abc"); show(b.subs); sfree(move(b.subs)); return 0; }
