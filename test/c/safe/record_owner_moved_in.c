/* an owner moved into a record's plain slot would be lost: the slot borrows, it owns nothing (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { own char *m = strdup("ab"); struct tok t; t.s = move(m); t.n = 2; printf("%s\n", t.s); return 0; }
