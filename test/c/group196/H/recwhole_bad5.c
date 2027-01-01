/* ... after its record was moved whole */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static void f(struct st *s) { char *b = s->v[0].name; struct job t = move(s->v[0]); free(t.name); puts(b); }
int main(void) { struct st s = {{{1, strdup("x")}}, 1}; f(&s); return 0; }
