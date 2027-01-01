/* a list that is linked with a new registration after a dead one */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) { for (; s; s = s->next) printf("%s ", s->ud ? s->ud : "-"); puts(""); }
static int on(struct bus *b, const char *u) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->ud = u; s->next = move(b->subs); b->subs = move(s); return 0; }
int main(void) { struct bus b = {0}; { char w[4] = "abc"; on(&b, w); } on(&b, "lit"); show(b.subs); sfree(move(b.subs)); return 0; }
