/* ... in the caller, after a call that frees the element */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static void f(struct st *s, int i) { free(s->v[i].name); }
int main(void) { struct st s = {{{1, strdup("x")}}, 1}; char *b = s.v[0].name; f(&s, 0); puts(b); return 0; }
