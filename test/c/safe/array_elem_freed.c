/* a local array of pointers holds new memory's pointer: a read of the element after the free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { const char *a[2]; char *m = strdup("ab"); if (!m) return 1; a[0] = m; a[1] = "x"; free(m); printf("%s\n", a[0]); return 0; }
