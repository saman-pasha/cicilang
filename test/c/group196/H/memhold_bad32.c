/* ... or dead later */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
int main(void) { struct sub t = {0}; { char w[4] = "abc"; own struct sub *s = mk(w); if (!s) return 1; t = *s; free(s); puts(t.ud); } puts(t.ud); sfree(move(t.next)); return 0; }
