/* ... and another unit's function */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static own struct sub *mk(const char *u) { own struct sub *s = calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
void out(const struct sub *s);
int main(void) { own struct sub *s = NULL; { char w[4] = "abc"; s = mk(w); } out(s); sfree(move(s)); return 0; }
