/* a parameter given a local's address stores that address, not the caller's borrow (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void f(struct tok *t, const char *s) { char buf[4] = "ab"; s = buf; t->s = s; }
int main(int c, char **v) { (void)c; struct tok t; f(&t, v[0]); printf("%d\n", t.s != 0); return 0; }
