/* ... into a record of the function, copied whole */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
int main(void) { struct bus c = {0}; { struct bus b = {0}; char w[4] = "abc"; own struct sub *s = calloc(1, sizeof *s); if (!s) return 1; s->ud = w; b.subs = move(s); c = b; } if (c.subs) puts(c.subs->ud); sfree(move(c.subs)); return 0; }
