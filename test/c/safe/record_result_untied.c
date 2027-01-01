/* a record with a parameter's borrow given back with no tie on the result has no owner behind in its caller (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static struct tok mk(const char *s, int n) { struct tok t; t.s = s; t.n = n; return t; }
int main(int c, char **v) { (void)c; struct tok t = mk(v[0], 3); printf("%d\n", t.n); return 0; }
