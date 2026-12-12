/* a record that holds new memory's pointer owns nothing: the memory is its pointer's to give back (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { char *m = strdup("ab"); if (!m) return 1; struct tok t = { m, 2 }; printf("%s %d\n", t.s, t.n); return 0; }
