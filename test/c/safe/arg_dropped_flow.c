/* new memory handed to a parameter that a flow stores in the caller's record has no owner (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void fill(struct tok *t, const char *s) { t->s = s; t->n = 1; }
int main(void) { struct tok t; fill(&t, strdup("x")); puts(t.s); return 0; }
