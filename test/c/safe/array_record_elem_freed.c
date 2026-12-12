/* a member of an element of a local array of records holds new memory's pointer: a read after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
struct grid { struct tok rows[2]; };
int main(void) { struct grid g; char *m = strdup("ab"); if (!m) return 1; g.rows[0].s = m; g.rows[1].s = "x"; free(m); printf("%s\n", g.rows[0].s); return 0; }
