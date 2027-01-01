/* the memory in a static local's record */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static void keep(int k) { static struct bus b; char w[4] = "abc"; if (k) { sfree(move(b.subs)); b.subs = mk(w); } else if (b.subs) puts(b.subs->ud); }
int main(void) { keep(1); keep(0); return 0; }
