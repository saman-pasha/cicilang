/* a record holds the pointer of a block's new memory: a read after the block freed it (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { struct tok t; { char *m = strdup("ab"); if (!m) return 1; t.s = m; t.n = 2; free(m); } printf("%s\n", t.s); return 0; }
