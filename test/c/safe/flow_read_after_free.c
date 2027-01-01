/* a local record that a flow gave new memory's pointer: a read after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void fill(struct tok *t, const char *s) { t->s = s; t->n = 1; }
int main(void) { char *m = strdup("q"); if (!m) return 1; struct tok t; fill(&t, m); free(m); printf("%s\n", t.s); return 0; }
