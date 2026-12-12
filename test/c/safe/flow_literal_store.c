/* a parameter's borrow stored through another parameter in a compound literal is no flow (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void f(struct tok *t, struct tok *u, const char *s) { t->s = s; t->n = 1; *u = (struct tok){ s, 1 }; }
int main(int c, char **v) { (void)c; struct tok a, b; f(&a, &b, v[0]); printf("%d %d\n", a.n, b.n); return 0; }
