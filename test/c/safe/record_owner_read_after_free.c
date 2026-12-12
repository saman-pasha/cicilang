/* a local record holds an owner's borrow: a read of it after the owner's free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { own char *m = strdup("ab"); struct tok t; t.s = m; t.n = 2; free(m); printf("%s\n", t.s); return 0; }
