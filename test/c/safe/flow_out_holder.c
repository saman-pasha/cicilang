/* a flow through a parameter's object that outlives the caller may not take a borrow of the caller's local (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void fill(struct tok *t, const char *s) { t->s = s; t->n = 1; }
static void bad(struct tok *out) { char buf[4] = "ab"; fill(out, buf); }
int main(void) { struct tok t; bad(&t); printf("%d\n", t.n); return 0; }
