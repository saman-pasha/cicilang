/* a stepped pointer into freed memory, read */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ps { const char *p; };
int main(void) { char *b = strdup("abcd"); if (!b) return 1; char *q = b; char *r = ++q; free(b); puts(r); return 0; }
