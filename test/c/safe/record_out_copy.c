/* a holder of a local's address copied whole into storage that outlives the function (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void put(struct tok *out) { char buf[4] = "ab"; struct tok t = { buf, 2 }; *out = t; }
int main(void) { struct tok t; put(&t); printf("%d\n", t.n); return 0; }
