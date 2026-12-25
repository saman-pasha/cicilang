/* the list handed to a function that reads its dead registrations */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static int on(struct bus *b, const char *u) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->ud = u; s->next = move(b->subs); b->subs = move(s); return 0; }
static void all(const struct bus *b) { for (const struct sub *s = b->subs; s; s = s->next) puts(s->ud); }
int main(void) { struct bus b = {0}; { char w[4] = "abc"; on(&b, w); all(&b); } all(&b); sfree(move(b.subs)); return 0; }
