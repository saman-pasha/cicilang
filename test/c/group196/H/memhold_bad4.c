/* the memory moved into the caller's object with a local's address in it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static void on(struct bus *b) { char w[4] = "abc"; own struct sub *s = calloc(1, sizeof *s); if (!s) return; s->ud = w; sfree(move(b->subs)); b->subs = move(s); }
int main(void) { struct bus b = {0}; on(&b); show(b.subs); sfree(move(b.subs)); return 0; }
