/* a local record holds an owner's borrow: a read of it after the owner went to an own parameter (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void take(own char *p) { free(p); }
int main(void) { own char *m = strdup("ab"); struct tok t = { m, 2 }; take(m); printf("%s\n", t.s); return 0; }
