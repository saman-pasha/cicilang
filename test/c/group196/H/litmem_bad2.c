#include <stdio.h>
#include <stdlib.h>
struct sub { int id; const char *ctx; own struct sub *next; }; struct bus { own struct sub *subs; };
static void on(struct bus *b, const char *ctx) { own struct sub *s = malloc(sizeof *s); if (!s) return; *s = (struct sub){1, ctx, move(b->subs)}; b->subs = move(s); }
int main(void) { struct bus b = {0}; { char w[4] = "abc"; on(&b, w); } puts(b.subs->ctx); while (b.subs) { own struct sub *s = move(b.subs); b.subs = move(s->next); free(s); } return 0; }
