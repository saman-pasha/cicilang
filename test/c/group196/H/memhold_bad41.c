/* two arrays of one name and two sizes */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
int main(void) { own struct sub *s = calloc(1, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s->ud = w; puts(s->ud); } { char w[8] = "defghi"; s->ud = w; } puts(s->ud); sfree(move(s)); return 0; }
