/* ... out of a record's member that holds an owner's borrow, read after the free */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ps { const char *p; };
int main(void) { struct ps l; own char *b = strdup("abcd"); if (!b) return 1; l.p = b; const char *s = ++l.p; free(b); puts(s); return 0; }
