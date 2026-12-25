/* ... a value read where a function stored it under no member's name */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
static void set(struct sub *s, const char *u) { s->ud = u; }
int main(void) { own struct sub *s = calloc(1, sizeof *s); if (!s) return 1; const char *t; { char w[4] = "ghi"; set(s, w); t = s->ud; } s->ud = "x"; puts(t); free(s); return 0; }
