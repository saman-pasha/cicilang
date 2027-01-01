/* a list's static item lets go nothing of what its array's other items hold: a read after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { char *m = strdup("a"); if (!m) return 1; const char *a[2] = { m, "x" }; free(m); puts(a[0]); return 0; }
