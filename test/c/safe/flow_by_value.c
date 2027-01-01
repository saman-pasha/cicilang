/* a holder handed by value to a function that keeps it in a global (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static struct tok g;
static void keep(struct tok t) { g = t; }
int main(void) { char buf[4] = "ab"; struct tok t = { buf, 2 }; keep(t); printf("%d\n", g.n); return 0; }
