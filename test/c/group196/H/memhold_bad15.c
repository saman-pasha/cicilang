/* a node taken out of the list that holds the dead borrow */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static int on(struct bus *b, const char *u) { own struct sub *s = malloc(sizeof *s); if (!s) return -1; s->ud = u; s->next = move(b->subs); b->subs = move(s); return 0; }
int main(void) { struct bus b = {0}; own char *p = strdup("abc"); if (!p) return 1; on(&b, p); free(p); own struct sub *s = move(b.subs); b.subs = NULL; if (s) puts(s->ud); sfree(move(s)); return 0; }
