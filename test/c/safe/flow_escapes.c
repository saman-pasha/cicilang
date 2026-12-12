/* a local record that a flow gave a local's borrow may not leave (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static void fill(struct tok *t, const char *s) { t->s = s; t->n = 1; }
static struct tok bad(void) { char buf[4] = "ab"; struct tok t; fill(&t, buf); return t; }
int main(void) { struct tok t = bad(); printf("%d\n", t.n); return 0; }
