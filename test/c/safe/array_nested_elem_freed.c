/* an element of an array in an element of a local array holds new memory's pointer: a read after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
struct grid { struct tok rows[2]; };
int main(void) { struct grid gs[2]; char *m = strdup("ab"); if (!m) return 1; gs[0].rows[1].s = m; gs[1].rows[0].s = "x"; free(m); printf("%s\n", gs[0].rows[1].s); return 0; }
