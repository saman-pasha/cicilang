/* a local record holds the pointer of new memory: a read of it after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { char *m = strdup("ab"); if (!m) return 1; struct tok t = { m, 2 }; free(m); printf("%s\n", t.s); return 0; }
